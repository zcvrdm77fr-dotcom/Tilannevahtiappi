import SwiftUI
import MapKit
import UserNotifications

struct Settings:View {
    @ObservedObject var model:Monitor
    let commit:(Zone)->Void
    @Environment(\.dismiss) var dismiss
    @State private var draft=Zone()
    @State private var enabled=false
    @State private var feedback=""
    @State private var working=false
    @State private var started=false
    @State private var position:MapCameraPosition = .automatic
    private var valid:Bool { !enabled || (draft.place != nil && !draft.kinds.isEmpty) }
    var body:some View {
        NavigationStack {
            Form{
                Section {
                    Toggle("Alueilmoitukset",isOn:$enabled)
                    if model.permission == .denied || UIApplication.shared.backgroundRefreshStatus != .available {
                        Button("Avaa iPhonen asetukset"){UIApplication.shared.open(URL(string:UIApplication.openSettingsURLString)!)}
                    }
                    if !model.alertError.isEmpty {Text(model.alertError).foregroundStyle(.orange)}
                } footer:{
                    Text("Uusista tiedotteista ilmoitetaan haun yhteydessä. iOS päättää taustapäivityksistä. Virransäästö ja sovelluksen pakkosulkeminen voivat estää haun.")
                }
                Section("Ilmoitusalue"){
                    NavigationLink {
                        CityPicker{p in draft.place=p;position=camera(draft)}
                    }label:{Label(draft.place?.name ?? "Hae paikkakuntaa",systemImage:"magnifyingglass")}
                    MapReader {reader in
                        Map(position:$position){
                            if let p=draft.place {
                                MapCircle(center:p.center,radius:draft.radius*1000)
                                    .foregroundStyle(teal.opacity(0.2)).stroke(teal,lineWidth:2)
                                Marker(p.name,coordinate:p.center).tint(teal)
                            }
                        }.frame(height:210).clipShape(RoundedRectangle(cornerRadius:14))
                        .onTapGesture {pt in
                            if let c=reader.convert(pt,from:.local) {
                                draft.place=Place(name:"Karttapiste",lat:c.latitude,lng:c.longitude)
                            }
                        }
                    }
                    HStack{Text("Säde");Spacer();Text("\(Int(draft.radius)) km").foregroundStyle(teal).bold()}
                    Slider(value:$draft.radius,in:1...200,step:1,onEditingChanged:{dragging in
                        if !dragging {position=camera(draft)}
                    }).accessibilityLabel("Säde kilometreinä")
                    Text("Valitse kunta tai napauta karttaa. Etäisyys lasketaan tapahtumamerkkiin. Poliisin tiedotteet sijoitetaan kunnan keskustaan.").font(.footnote).foregroundStyle(.secondary)
                }
                Section("Ilmoitettavat tapahtumat"){
                    ForEach(Kind.allCases,id:\.self){k in
                        Toggle(isOn:Binding(get:{draft.kinds.contains(k)},set:{yes in
                            if yes {draft.kinds.insert(k)} else {draft.kinds.remove(k)}
                        })){Label(k == .air ? "Droonit ja muu ilmatila" : k.name,systemImage:k.icon).foregroundStyle(k.tint)}
                    }
                }
                Section{
                    if !valid {Text("Valitse alue ja vähintään yksi aihe.").foregroundStyle(.orange)}
                    Button("Lähetä testi-ilmoitus"){
                        Task {
                            guard await model.authorize() else {feedback="Salli ilmoitukset iPhonen asetuksissa.";return}
                            let c=UNMutableNotificationContent()
                            c.title="Tilannevahti · Testi"
                            c.body="Testi-ilmoitus onnistui. "+draft.label
                            c.sound = .default
                            do {
                                try await alerts.add(UNNotificationRequest(identifier:"test",content:c,trigger:UNTimeIntervalNotificationTrigger(timeInterval:3,repeats:false)))
                                feedback="Testi ajastettu kolmen sekunnin päähän."
                            } catch { feedback="Testin lähetys ei onnistunut." }
                        }
                    }
                    Button("Tallenna asetukset"){apply()}.disabled(!valid || working)
                }
                Section("Viimeisin onnistunut haku"){
                    LabeledContent("Poliisi",value:model.snapshot.policeAt?.formatted(date:.abbreviated,time:.shortened) ?? "–")
                    LabeledContent("Fintraffic",value:model.snapshot.trafficAt?.formatted(date:.abbreviated,time:.shortened) ?? "–")
                    Text("Epävirallinen kooste. Tiedotteet voivat viivästyä tai puuttua. Tarkista ohjeet alkuperäisestä lähteestä. Ilmoitukset eivät korvaa viranomaisten vaaratiedotteita.")
                    Text("Alue, tallennetut tapahtumat ja asetukset pysyvät laitteella. Kartta käyttää Apple Mapsia. Kunnat © Tilastokeskus ja GeoNames. Liikennetiedot © Fintraffic / Digitraffic, CC BY 4.0. Sijainteja ja otsikoita on yksinkertaistettu.")
                    Link("Poliisin julkaisut",destination:URL(string:"https://poliisi.fi/rss-syotteet")!)
                    Link("Digitraffic",destination:URL(string:"https://www.digitraffic.fi/")!)
                    Link("CC BY 4.0",destination:URL(string:"https://creativecommons.org/licenses/by/4.0/deed.fi")!)
                }.font(.footnote)
            }.navigationTitle("Alue ja ilmoitukset").navigationBarTitleDisplayMode(.inline)
            .toolbar{
                ToolbarItem(placement:.cancellationAction){Button("Peru"){dismiss()}}
                ToolbarItem(placement:.confirmationAction){Button("Tallenna"){apply()}.disabled(!valid || working)}
            }
            .safeAreaInset(edge:.bottom){
                if !feedback.isEmpty {Text(feedback).font(.footnote.bold()).padding().background(.ultraThinMaterial,in:Capsule()).onTapGesture{feedback=""}}
            }
            .onAppear{
                if !started {started=true;draft=model.zone;enabled=draft.since != nil;position=camera(draft)}
            }
        }
    }
    func apply(){
        working=true
        Task {
            defer {working=false}
            if enabled {
                guard await model.authorize() else {feedback="Salli ilmoitukset iPhonen asetuksista.";return}
                draft.since=Date()
            } else {draft.since=nil}
            commit(draft)
            dismiss()
        }
    }
}
struct CityPicker:View {
    let pick:(Place)->Void
    @Environment(\.dismiss) var dismiss
    @State private var query=""
    var body:some View {
        List(Place.all.filter{query.isEmpty || $0.name.localizedCaseInsensitiveContains(query)}){p in
            Button(p.name){pick(p);dismiss()}
        }.navigationTitle("Paikkakunta").searchable(text:$query,prompt:"Esim. Naantali")
    }
}
