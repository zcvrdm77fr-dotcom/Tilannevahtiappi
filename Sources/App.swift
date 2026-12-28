import SwiftUI
import MapKit
import UserNotifications

let teal=Color(red:0.19,green:0.89,blue:0.74)
let night=Color(red:0.045,green:0.08,blue:0.125)
extension Kind {
    var tint:Color {
        switch self {
        case .crime:return .pink
        case .traffic:return .blue
        case .fire:return .orange
        case .danger:return .yellow
        case .air:return .purple
        }
    }
}
func camera(_ z:Zone)->MapCameraPosition {
    let center=z.place?.center ?? CLLocationCoordinate2D(latitude:62.6,longitude:25.7)
    let size=z.place == nil ? 670000 : max(3500,z.radius*2600)
    return .region(MKCoordinateRegion(center:center,latitudinalMeters:size,longitudinalMeters:size))
}
struct Pin:View {
    let kind:Kind
    var body:some View {
        Image(systemName:kind.icon).font(.system(size:15,weight:.bold))
          .foregroundStyle(kind == .danger ? .black : .white).frame(width:36,height:36)
          .background(kind.tint.gradient,in:Circle())
          .overlay(Circle().stroke(.white.opacity(0.55),lineWidth:1.5)).shadow(color:kind.tint.opacity(0.45),radius:7)
    }
}
struct Row:View {
    let item:Notice
    var body:some View {
        HStack(spacing:14){
            Pin(kind:item.type)
            VStack(alignment:.leading,spacing:5){
                HStack{
                    Text(item.city).foregroundStyle(item.type.tint).lineLimit(1)
                    Spacer()
                    Text(item.date,format:.dateTime.day().month().hour().minute()).foregroundStyle(.secondary)
                }.font(.caption.bold())
                Text(item.title).font(.subheadline.weight(.semibold)).multilineTextAlignment(.leading)
            }
        }.padding(.vertical,6).contentShape(Rectangle())
    }
}
struct Home:View {
    @ObservedObject var model:Monitor
    @Environment(\.scenePhase) var phase
    @State private var page=0
    @State private var category:Kind?
    @State private var local=false
    @State private var days=7
    @State private var position:MapCameraPosition = .automatic
    @State private var query=""
    @State private var group:[Notice]=[]
    @State private var pickGroup=false
    @State private var first=true
    var items:[Notice] {
        let start=Date().addingTimeInterval(-Double(days)*86400)
        let base=page==3 ? model.saved : model.all
        return base.filter{ r in
            if page==2 {return r.drone==true}
            if page==3 {return true}
            return (days==0 || r.date>=start) && (category==nil || category==r.type)
                && (!local || model.zone.includes(r))
                && (page != 1 || query.isEmpty || (r.city+" "+r.title).localizedCaseInsensitiveContains(query))
        }
    }
    var top:some View {
        HStack(spacing:12){
            Image(systemName:"scope").font(.title2.bold()).foregroundStyle(night)
                .frame(width:36,height:36).background(teal,in:RoundedRectangle(cornerRadius:11))
            VStack(alignment:.leading,spacing:2) {
                Text("Tilannevahti").font(.title3.bold())
                if model.busy {Text("Päivitetään…").font(.caption).foregroundStyle(.secondary)}
                else if model.issue.isEmpty,let stamp=model.snapshot.policeAt {
                    Text("Haettu \(stamp,style:.time)").font(.caption).foregroundStyle(teal)
                } else {Text("Suomen tapahtumat").font(.caption).foregroundStyle(.secondary)}
            }
            Spacer()
            Button{Task{_=await model.refresh()}}label:{Image(systemName:"arrow.clockwise").frame(width:38,height:44)}.disabled(model.busy).accessibilityLabel("Päivitä")
            Button{model.showSettings=true}label:{
                Image(systemName:model.zone.since==nil ? "bell" : "bell.fill").frame(width:44,height:44)
                .background(teal.opacity(0.13),in:Circle())
            }.accessibilityLabel("Alue ja ilmoitukset")
        }.padding(.horizontal).padding(.vertical,8)
    }
    var controls:some View {
        ScrollView(.horizontal,showsIndicators:false){
            HStack(spacing:9){
                Button{
                    if model.zone.place==nil {model.showSettings=true}
                    else {local.toggle();position=camera(local ? model.zone : Zone())}
                }label:{Label(local ? model.zone.label : "Oma alue",systemImage:"location.circle.fill")}
                .foregroundStyle(local ? night:teal).padding(10).background(local ? teal:teal.opacity(0.12),in:Capsule())
                Menu{
                    Button("Kaikki aiheet"){category=nil}
                    ForEach(Kind.allCases,id:\.self){k in Button(k.name,systemImage:k.icon){category=k}}
                }label:{Label(category?.name ?? "Aiheet",systemImage:"slider.horizontal.3")}
                .padding(10).background(.white.opacity(0.09),in:Capsule())
                Menu{
                    ForEach([1,7,30,0],id:\.self){n in Button(n==0 ? "Koko arkisto" : "\(n) vrk"){days=n}}
                }label:{Label(days==0 ? "Arkisto" : "\(days) vrk",systemImage:"clock")}
                .padding(10).background(.white.opacity(0.09),in:Capsule())
            }.font(.subheadline.weight(.semibold)).padding(.horizontal).padding(.bottom,9)
        }
    }
    func list(_ rows:[Notice]) -> some View {
        List {
            if page==2 {Text("Poliisin julkaisemat droonitapaukset. Arkisto ei seuraa lentoja reaaliajassa.").font(.footnote).foregroundStyle(.secondary)}
            if rows.isEmpty { Text(page==3 ? "Tallenna tiedote sen kirjanmerkistä." : "Tällä rajauksella ei ole tiedotteita.").foregroundStyle(.secondary) }
            ForEach(rows){item in
                Button{model.selected=item}label:{Row(item:item)}.buttonStyle(.plain)
                    .listRowBackground(night)
            }
        }.listStyle(.plain).scrollContentBackground(.hidden).refreshable{_=await model.refresh()}
    }
    var map:some View {
        let rows=items
        let groups=Dictionary(grouping:rows){"\($0.lat)/\($0.lng)"}
        return VStack(spacing:0){
            Map(position:$position){
                if let p=model.zone.place,local || model.zone.since != nil {
                    MapCircle(center:p.center,radius:model.zone.radius*1000)
                      .foregroundStyle(teal.opacity(0.11)).stroke(teal,lineWidth:2)
                }
                ForEach(groups.keys.sorted(),id:\.self){key in
                    if let matches=groups[key], let r=matches.first {
                        Annotation(r.city,coordinate:r.point){
                            Button {
                                if matches.count>1 {group=matches;pickGroup=true}
                                else {model.selected=r}
                            } label:{
                                Pin(kind:r.type).overlay(alignment:.topTrailing){
                                    if matches.count>1 {
                                        Text("\(matches.count)").font(.caption2.bold()).foregroundStyle(.white)
                                            .padding(4).background(night,in:Circle()).offset(x:6,y:-6)
                                    }
                                }
                            }.accessibilityLabel("\(r.city), \(matches.count) tapahtumaa")
                        }
                    }
                }
            }.mapStyle(.standard(elevation:.flat,emphasis:.muted,pointsOfInterest:.excludingAll))
            .mapControls{MapCompass();MapScaleView()}
            .overlay(alignment:.bottomTrailing){
                Button{position=camera(local ? model.zone : Zone())}label:{
                    Image(systemName:"viewfinder").font(.title3).frame(width:44,height:44).background(night,in:Circle())
                }.padding(.trailing,12).padding(.bottom,32).accessibilityLabel("Keskitä kartta")
            }
            HStack{
                Text("Tapahtumat").font(.headline)
                Text("\(rows.count)").font(.caption.bold()).foregroundStyle(teal)
                Spacer()
                Button("Näytä lista"){page=1}.font(.subheadline.bold())
            }.padding(.horizontal).padding(.top,12)
            if let newest=rows.first {
                Button{model.selected=newest}label:{Row(item:newest).lineLimit(2)}
                    .buttonStyle(.plain).padding(.horizontal).padding(.vertical,4)
            } else {Text("Ei tiedotteita valituilla rajauksilla").font(.footnote).padding()}
        }
    }
    var body:some View {
        VStack(spacing:0){
            top
            if !model.issue.isEmpty {
                Text(model.issue).font(.caption).foregroundStyle(.yellow).padding(.bottom,6)
            }
            if page<2 {controls}
            TabView(selection:$page){
                map.tag(0).tabItem{Label("Kartta",systemImage:"map.fill")}
                NavigationStack{list(items).searchable(text:$query,prompt:"Paikkakunta tai tapahtuma")}
                    .tag(1).tabItem{Label("Tiedotteet",systemImage:"list.bullet")}
                list(items).tag(2).tabItem{Label("Droonit",systemImage:"airplane")}
                list(items).tag(3).tabItem{Label("Tallessa",systemImage:"bookmark.fill")}
            }
        }.background(night)
        .sheet(isPresented:$model.showSettings){Settings(model:model){z in
            model.apply(z)
            local=z.place != nil
            category=nil;query="";page=0;position=camera(z)
        }}
        .sheet(item:$model.selected){r in NavigationStack{Detail(model:model,r:r)}.presentationDetents([.medium,.large])}
        .sheet(isPresented:$pickGroup){
            NavigationStack{List(group){item in NavigationLink{Detail(model:model,r:item)}label:{Row(item:item)}}
                .navigationTitle(group.first?.city ?? "Tiedotteet")
                .toolbar{Button("Sulje"){pickGroup=false}}}
        }
        .task {
            if first {
                first=false
                if model.zone.place != nil {local=true}
                position=camera(model.zone)
                model.schedule()
            }
        }
        .task(id:phase){
            guard phase == .active else {return}
            while !Task.isCancelled {
                _=await model.refresh()
                do {try await Task.sleep(nanoseconds:300_000_000_000)} catch {return}
            }
        }
    }
}
struct Detail:View {
    @ObservedObject var model:Monitor
    let r:Notice
    @Environment(\.dismiss) var dismiss
    var body:some View {
        ScrollView {
            VStack(alignment:.leading,spacing:15){
                Label(r.city,systemImage:r.type.icon).foregroundStyle(r.type.tint).font(.headline)
                Text(r.title).font(.title2.bold())
                Text(r.source+" · "+r.date.formatted(date:.abbreviated,time:.shortened)).foregroundStyle(.secondary)
                if let day=r.observed { Text("Havainto "+day) }
                if !r.active { Text("Päättynyt tiedote").foregroundStyle(.orange) }
                if !r.body.isEmpty {Text(r.body)}
                Map(initialPosition:.region(.init(center:r.point,latitudinalMeters:16000,longitudinalMeters:16000))){
                    Marker(r.city,coordinate:r.point).tint(r.type.tint)
                }.frame(height:170).clipShape(RoundedRectangle(cornerRadius:18))
                Text(r.hint).font(.caption).foregroundStyle(.secondary)
                if let url=URL(string:r.url) {
                    Link(destination:url){Label(r.source=="Poliisi" ? "Lue poliisin tiedote" : "Avaa Fintraffic",systemImage:"arrow.up.right.square")}
                }
            }.frame(maxWidth:.infinity,alignment:.leading).padding()
        }.toolbar{
            ToolbarItem(placement:.primaryAction){
                Button{model.bookmark(r)}label:{Image(systemName:model.saved.contains{$0.id==r.id} ? "bookmark.fill":"bookmark")}.accessibilityLabel("Vaihda tallennusta")
            }
            ToolbarItem(placement:.confirmationAction){Button("Valmis"){dismiss()}}
        }
    }
}
@main struct Tilannevahti:App {
    @UIApplicationDelegateAdaptor(Delegate.self) var delegate
    var body:some Scene {
        WindowGroup {
            Home(model:Monitor.shared).tint(teal).preferredColorScheme(.dark)
                .environment(\.locale,Locale(identifier:"fi_FI"))
        }
    }
}
