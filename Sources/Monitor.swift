import SwiftUI
import BackgroundTasks
import UserNotifications

let taskID = "fi.tilannevahti.refresh"
let alerts = UNUserNotificationCenter.current()
func read<T:Codable>(_ key:String,_ fallback:T) -> T {
    guard let data=UserDefaults.standard.data(forKey:key) else {return fallback}
    return (try? JSONDecoder().decode(T.self,from:data)) ?? fallback
}
func save<T:Codable>(_ key:String,_ value:T) {
    if let data=try? JSONEncoder().encode(value) {UserDefaults.standard.set(data,forKey:key)}
}

@MainActor final class Monitor: ObservableObject {
    static let shared = Monitor()
    @Published var zone = read("zone",Zone())
    @Published var snapshot = read("snapshot",Snapshot())
    @Published var busy=false
    @Published var issue=""
    @Published var permission:UNAuthorizationStatus = .notDetermined
    @Published var selected:Notice?
    @Published var showSettings=false
    @Published var saved=read("saved",[Notice]())
    @Published var alertError=""
    private var revision=0
    func bookmark(_ r:Notice) {
        if saved.contains(where:{$0.id==r.id}) { saved.removeAll{$0.id==r.id} }
        else {saved.insert(r,at:0)}
        save("saved",saved)
    }
    var all:[Notice] {
        let roads = (snapshot.trafficAt?.timeIntervalSinceNow ?? -9999) > -3600 ? snapshot.traffic.filter{$0.active} : []
        return (snapshot.police + roads + Notice.archive).sorted{$0.time > $1.time}
    }
    func schedule(){
        BGTaskScheduler.shared.cancel(taskRequestWithIdentifier:taskID)
        guard zone.since != nil else {return}
        let request=BGAppRefreshTaskRequest(identifier:taskID)
        request.earliestBeginDate=Date().addingTimeInterval(900)
        do {try BGTaskScheduler.shared.submit(request)}
        catch { alertError="Taustahaku ei ole käytössä. Tarkista iPhonen taustapäivitykset." }
    }
    func authorize() async -> Bool {
        let allowed=(try? await alerts.requestAuthorization(options:[.alert,.sound])) ?? false
        permission=await alerts.notificationSettings().authorizationStatus
        return allowed
    }
    func apply(_ value:Zone) {
        revision+=1
        zone=value
        save("zone",zone)
        alertError=""
        schedule()
        if zone.since==nil {
            alerts.removeAllPendingNotificationRequests()
            alerts.removeAllDeliveredNotifications()
        }
    }
    func notify(_ items:[Notice]) async {
        guard let first=items.first else {return}
        let content=UNMutableNotificationContent()
        content.title=items.count==1 ? first.city+" · "+first.type.name : "\(items.count) uutta tiedotetta alueellasi"
        content.body=items.count==1 ? first.title : first.city+" · "+first.title
        content.sound = .default
        content.threadIdentifier="tilanne"
        if let data=try? JSONEncoder().encode(first) {content.userInfo=["notice":data.base64EncodedString()]}
        let version=revision
        do {
            try await alerts.add(UNNotificationRequest(identifier:first.id,content:content,trigger:nil))
            if version==revision { snapshot.notified=Array((items.map(\.id)+snapshot.notified).prefix(1000)) }
        } catch {alertError="Ilmoituksen lähetys epäonnistui."}
    }
    func refresh() async -> Bool {
        guard !busy else {return true}
        busy=true
        defer {busy=false}
        permission=await alerts.notificationSettings().authorizationStatus
        async let police = Source.police.fetch()
        async let traffic = Source.traffic.fetch()
        let (p,t)=await (police,traffic)
        guard !Task.isCancelled else {return false}
        if let p {snapshot.police=p;snapshot.policeAt=Date()}
        if let t {snapshot.traffic=t;snapshot.trafficAt=Date()}
        issue = p==nil && t==nil ? "Yhteys katkesi · näytetään tallennettuja tietoja" : p==nil ? "Poliisin haku viivästyy" : t==nil ? "Fintrafficin haku viivästyy" : ""
        if zone.since != nil && (permission == .authorized || permission == .provisional) {
            var known=Set(snapshot.notified)
            let fresh=((p ?? []) + (t ?? [])).sorted{$0.time > $1.time}.filter{
                zone.matches($0) && $0.date.timeIntervalSinceNow > -86400 && known.insert($0.id).inserted
            }
            await notify(fresh)
        }
        save("snapshot",snapshot)
        return p != nil || t != nil
    }
}

final class Delegate:NSObject,UIApplicationDelegate,UNUserNotificationCenterDelegate {
    func application(_ application:UIApplication,didFinishLaunchingWithOptions options:[UIApplication.LaunchOptionsKey:Any]?=nil)->Bool {
        alerts.delegate=self
        BGTaskScheduler.shared.register(forTaskWithIdentifier:taskID,using:.main){ task in
            let job=Task { @MainActor in
                Monitor.shared.schedule()
                let ok=await Monitor.shared.refresh()
                task.setTaskCompleted(success:ok)
            }
            task.expirationHandler={job.cancel()}
        }
        return true
    }
    func userNotificationCenter(_ center:UNUserNotificationCenter,willPresent notification:UNNotification,withCompletionHandler completion:@escaping(UNNotificationPresentationOptions)->Void){
        completion([.banner,.list,.sound])
    }
    func userNotificationCenter(_ center:UNUserNotificationCenter,didReceive response:UNNotificationResponse,withCompletionHandler completion:@escaping()->Void){
        if let text=response.notification.request.content.userInfo["notice"] as? String, let data=Data(base64Encoded:text),
           let item=try? JSONDecoder().decode(Notice.self,from:data){
            Task { @MainActor in
                Monitor.shared.showSettings=false
                Monitor.shared.selected=item
            }
        }
        completion()
    }
}
