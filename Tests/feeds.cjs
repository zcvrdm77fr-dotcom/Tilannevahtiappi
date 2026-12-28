const fs=require('node:fs'),vm=require('node:vm'),assert=require('node:assert/strict')
const places=require('../Resources/places.json'),archive=require('../Resources/reports.json')
const c={places,archive}
vm.runInNewContext(fs.readFileSync('Resources/feeds.js','utf8'),c)
assert.equal(places.length,308)
assert.equal(c.locate('Kolari Turussa').name,'Turku')
assert.equal(c.locate('Rikosepäily Naantalissa').name,'Naantali')
assert.equal(c.locate('Turussa ja Helsingissä'),undefined)
assert.equal(vm.runInNewContext("isDrone('Droonihavainto')",c),true)
assert.equal(c.classify('Ilmatilaloukkaus'), 'air')
const i='<item><title>Kolari Turussa</title><link>https://poliisi.fi/-/esimerkki</link><pubDate>Mon, 28 Dec 2026 10:00:00 GMT</pubDate></item>'
const data=JSON.parse(c.readFeed('Poliisi','<rss>'+i+i+'</rss>',Date.parse('2026-12-28T10:01Z')))
assert.equal(data.length,1)
assert.equal(data[0].city,'Turku')
assert.equal(c.readFeed('Fintraffic','{"features":[]}',Date.now()),'[]')
for(const [n,p] of [['Poliisi','../police'],['Fintraffic','../traffic']])if(fs.existsSync(p)){
 const rows=JSON.parse(c.readFeed(n,fs.readFileSync(p,'utf8'), Date.now()))
 console.log(n,rows.length,rows[0]?.city)
}
