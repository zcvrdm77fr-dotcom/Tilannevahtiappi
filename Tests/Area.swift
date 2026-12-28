import Foundation
@main struct AreaTests {
    static func main() {
        let city=Place.all.first{$0.name=="Naantali"}!
        let now=Date()
        let day=DateFormatter()
        day.locale=Locale(identifier:"en_US_POSIX")
        day.timeZone=TimeZone(secondsFromGMT:0)
        day.dateFormat="EEE, dd MMM yyyy HH:mm:ss Z"
        let entry="<item><title>Kolari Turussa</title><link>https://poliisi.fi/-/esimerkkitiedote</link><pubDate>\(day.string(from:now))</pubDate></item>"
        let result=Source.police.parse("<rss>"+entry+entry+"</rss>")!
        precondition(result.count==1 && result[0].city=="Turku")
        let r=result[0]
        precondition(Notice.archive.count>=30)
        precondition(Place.all.count==308)
        var s=Zone(place:city,radius:25,kinds:[.traffic],since:nil)
        precondition(!s.matches(r))
        s.since=now.addingTimeInterval(-60)
        precondition(s.matches(r))
        s.radius=2
        precondition(!s.matches(r))
        s.radius=25
        s.kinds=[.fire]
        precondition(!s.matches(r))
        s.kinds=[.traffic]
        s.since=now.addingTimeInterval(60)
        precondition(!s.matches(r))
        precondition(Source.traffic.parse("{\"features\":[]}")?.isEmpty == true)
        precondition(Source.police.parse("<html>Error</html>")==nil)
        print("Alue, aikarajaus, tapahtumatyypit ja lähteet OK")
    }
}
