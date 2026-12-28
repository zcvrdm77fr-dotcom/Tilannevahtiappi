import Foundation
import CoreLocation
import JavaScriptCore

func file(_ name: String) -> Data {
    (try? Data(contentsOf: Bundle.main.bundleURL.appendingPathComponent(name))) ?? Data()
}
func dateOf(_ s: String) -> Date? {
    let fmt = ISO8601DateFormatter()
    fmt.formatOptions = [.withInternetDateTime,.withFractionalSeconds]
    return fmt.date(from:s) ?? ISO8601DateFormatter().date(from:s)
}
enum Kind: String, Codable, CaseIterable {
    case crime, danger, traffic, fire, air
    var name:String {
        switch self {
        case .crime: return "Rikokset"
        case .danger: return "Vaaratilanteet"
        case .traffic: return "Liikenne"
        case .fire: return "Tulipalot"
        case .air: return "Ilmatila"
        }
    }
    var icon:String {
        switch self {
        case .crime:return "shield.lefthalf.filled"
        case .danger:return "exclamationmark.triangle.fill"
        case .traffic:return "car.fill"
        case .fire:return "flame.fill"
        case .air:return "airplane"
        }
    }
}
struct Place: Codable, Identifiable {
    let name:String, lat:Double, lng:Double
    var id:String { name }
    var center: CLLocationCoordinate2D { .init(latitude:lat, longitude:lng) }
    static let all = ((try? JSONDecoder().decode([Place].self,from:file("places.json"))) ?? []).sorted{$0.name.localizedCompare($1.name) == .orderedAscending}
}
struct Notice: Codable, Identifiable {
    let id:String, city:String, lat:Double, lng:Double, type:Kind, title:String, body:String
    let time:String, source:String, url:String, accuracy:String
    let end:String?, drone:Bool?, observed:String?
    var point: CLLocationCoordinate2D { .init(latitude:lat,longitude:lng) }
    var date:Date { dateOf(time) ?? .distantPast }
    var active:Bool { end.flatMap(dateOf).map{$0 > Date()} ?? true }
    var hint:String {
        switch accuracy {
        case "city":return "Kunnan keskipiste, suuntaa antava sijainti"
        case "area":return "Laajan alueen likimääräinen keskipiste"
        case "road":return "Tieosuuden likimääräinen sijainti"
        default:return "Liikennetiedotteen ilmoittama piste"
        }
    }
    static let archive = (try? JSONDecoder().decode([Notice].self,from:file("reports.json"))) ?? []
}
struct Zone:Codable {
    var place:Place?
    var radius:Double = 30
    var kinds = Set(Kind.allCases)
    var since:Date?
    var label:String { place.map { $0.name + " · " + String(Int(radius)) + " km" } ?? "Valitse alue" }
    func includes(_ r:Notice) -> Bool {
        guard let p = place else { return false }
        let a = CLLocation(latitude:p.lat,longitude:p.lng)
        return a.distance(from:CLLocation(latitude:r.lat,longitude:r.lng)) <= radius * 1000
    }
    func matches(_ r:Notice) -> Bool {
        guard let start = since, r.date >= start, r.active, kinds.contains(r.type) else {return false}
        return includes(r)
    }
}
struct Snapshot:Codable {
    var police:[Notice] = [], traffic:[Notice] = []
    var policeAt:Date?, trafficAt:Date?
    var notified:[String] = []
}
enum Source:String {
    case police = "Poliisi", traffic = "Fintraffic"
    var url:String {
        self == .police ? "https://poliisi.fi/uutishuone/-/asset_publisher/Y5EKMNXbjFZD/rss" : "https://tie.digitraffic.fi/api/traffic-message/v2/traffic-announcements"
    }
    func fetch() async -> [Notice]? {
        var req = URLRequest(url:URL(string:url)!,cachePolicy:.reloadIgnoringLocalCacheData,timeoutInterval:14)
        req.setValue("Tilannevahti/1.0 (iOS)", forHTTPHeaderField:"User-Agent")
        if self == .traffic {
            req.setValue("Tilannevahti/1.0",forHTTPHeaderField:"Digitraffic-User")
            req.setValue("application/json",forHTTPHeaderField:"Accept")
            req.setValue("gzip",forHTTPHeaderField:"Accept-Encoding")
        }
        guard let (data,reply) = try? await URLSession.shared.data(for:req),
              (reply as? HTTPURLResponse)?.statusCode == 200, data.count < 15000000,
              let raw = String(data:data,encoding:.utf8), !Task.isCancelled else {return nil}
        return parse(raw)
    }
    // Only the bundled parser runs. Feed text is a function argument.
    func parse(_ raw:String) -> [Notice]? {
        guard let js = JSContext(), let script = String(data:file("feeds.js"), encoding:.utf8),
              let places = try? JSONSerialization.jsonObject(with:file("places.json")),
              let archive = try? JSONSerialization.jsonObject(with:file("reports.json")) else {return nil}
        js.setObject(places,forKeyedSubscript:"places" as NSString)
        js.setObject(archive,forKeyedSubscript:"archive" as NSString)
        js.evaluateScript(script)
        guard js.exception == nil, let fn = js.objectForKeyedSubscript("readFeed"),
              let result = fn.call(withArguments:[rawValue,raw,Date().timeIntervalSince1970*1000])?.toString(),
              js.exception == nil else { return nil }
        return try? JSONDecoder().decode([Notice].self,from:Data(result.utf8))
    }
}
