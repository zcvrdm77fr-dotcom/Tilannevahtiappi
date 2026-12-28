const linked = new Set(archive.map((r) => r.url));
for (const slug of [
  "pyhajarven-havukkamaen-eristysalue-on-purettu",
  "pyhajarvella-alas-ammuttu-ohjus-raivattiin-onnistuneesti",
  "poliisi-etsii-keminmaassa-kadonnutta-miesta",
  "poliisi-pyytaa-havaintoja-keminmaasta-kadonneesta-miehesta",
  "poliisi-on-aloittanut-esitutkinnan-kahdesta-murhan-yrityksesta-kouvolassa",
  "poliisilla-on-usean-partion-tehtava-kouvolassa",
  "liikenneonnettomuus-pieksamaella",
  "vakivaltarikos-yksityisasunnossa-turussa"
]) linked.add("https://poliisi.fi/-/" + slug);
const irregular = {
  Helsinki: "Helsingi",
  Turku: "Turu",
  Tampere: "Tamperee",
  Porvoo: "Porvoo",
  Rauma: "Rauma",
  Lahti: "Lahde",
  Vaasa: "Vaasa",
  Hamina: "Hamina",
  Pori: "Pori",
  Oulu: "Oulu",
  Hanko: "Hango",
  Raahe: "Raahee",
  Sodankyl\u00E4: "Sodankyl\xE4",
  Iitti: "Iiti",
  Ii: "Ii",
  Hailuoto: "Hailuodo",
  Kemi: "Kemi",
  Lieto: "Liedo",
  Kitee: "Kitee",
  Kangasala: "Kangasala",
  Kurikka: "Kurika",
  J\u00E4ms\u00E4: "J\xE4ms\xE4",
  Juuka: "Juua",
  Hattula: "Hattula",
  Muhos: "Muhokse",
  Keminmaa: "Keminmaa",
  Sastamala: "Sastamala",
  Vihti: "Vihdi",
  Kannus: "Kannukse",
  Alavus: "Alavude",
  Varkaus: "Varkaude",
  K\u00E4rk\u00F6l\u00E4: "K\xE4rk\xF6l\xE4",
  Nokia: "Nokia",
  Yl\u00F6j\u00E4rvi: "Yl\xF6j\xE4rve",
  P\u00E4lk\u00E4ne: "P\xE4lk\xE4nee",
  Sievi: "Sievi",
  Uusikaupunki: "Uudenkaupungi",
  Kankaanp\u00E4\u00E4: "Kankaanp\xE4\xE4",
  Keitele: "Keitelee",
  Punkalaidun: "Punkalaitume",
  Lemp\u00E4\u00E4l\u00E4: "Lemp\xE4\xE4l\xE4",
  Loppi: "Lope",
  Luoto: "Luodo",
  Outokumpu: "Outokummu",
  Orip\u00E4\u00E4: "Orip\xE4\xE4",
  Kihni\u00F6: "Kihni\xF6",
  Paimio: "Paimio",
  Kustavi: "Kustavi",
  Virrat: "Virroi",
  Salo: "Salo",
  Akaa: "Akaa",
  Kaskinen: "Kaskisi",
  Ikaalinen: "Ikaalisi",
  Kaarina: "Kaarina",
  H\u00E4meenkyr\u00F6: "H\xE4meenkyr\xF6",
  Kouvola: "Kouvola",
  Kuortane: "Kuortanee",
  Liminka: "Liminga",
  P\u00F6yty\u00E4: "P\xF6yty\xE4",
  Sysm\u00E4: "Sysm\xE4",
  Nurmes: "Nurmekse",
  Lepp\u00E4virta: "Lepp\xE4virra",
  Kittil\u00E4: "Kittil\xE4",
  Savitaipale: "Savitaipalee",
  Mustasaari: "Mustasaare",
  Luhanka: "Luhanga",
  Saarij\u00E4rvi: "Saarij\xE4rve",
  Savonlinna: "Savonlinna",
  Rautalampi: "Rautalamme",
  Pudasj\u00E4rvi: "Pudasj\xE4rve",
  Heinola: "Heinola"
};
function stem(s) {
  return irregular[s] || s.replace(/joki$/, "joe").replace(/järvi$/, "j\xE4rve").replace(/vesi$/, "vede").replace(/mäki$/, "m\xE4e").replace(/lahti$/, "lahde").replace(/niemi$/, "nieme").replace(/koski$/, "koske").replace(/saari$/, "saare").replace(/salmi$/, "salme").replace(/ranta$/, "ranna").replace(/lampi$/, "lamme").replace(/kaupunki$/, "kaupungi").replace(/nen$/, "se").replace(/kka$/, "ka");
}
const words = /* @__PURE__ */ new Map();
for (const place of places) {
  const n = place.name;
  const root = stem(n);
  const names = [n, root + "n", root + "ssa", root + "ss\xE4", root + "sta", root + "st\xE4", root + "lla", root + "ll\xE4", root + "lta", root + "lt\xE4", root + "lle", n + n.at(-1) + "n", root + "seen", n + "seen", root + "hen"];
  if (n === "Iitti") names.push("Iitiss\xE4", "Iitist\xE4", "Iittiin");
  if (n === "Huittinen") names.push("Huittisten", "Huittisissa", "Huittisista");
  if (n === "Raahe") names.push("Raahen", "Raahessa", "Raahesta", "Raaheen");
  if (n === "Tampere") names.push("Tampereen", "Tampereella", "Tampereelta", "Tampereelle");
  if (n === "Helsinki") names.push("Helsinkiin");
  if (n === "Turku") names.push("Turkuun");
  for (const w of names) words.set(w, place);
}
function locate(text) {
  const cleaned = text.replace(/^(?:Kolari|Varkaus)(?=\s|$|[,.!?:])/u, "").replace(new RegExp("\\p{Lu}[\\p{L}-]+n (?:poliisilaito|poliisin|k\xE4r\xE4j\xE4oikeu|seudun|seudulla|hovioikeu|alueen poliisi)", "gu"), " ");
  const hits = (cleaned.match(/[\p{L}-]+/gu) || []).map((w) => words.get(w)).filter((w) => !!w);
  return hits.length && hits.every((p) => p === hits[0]) ? hits[0] : void 0;
}
const isDrone = (text) => /droon|drone|lennok|miehittämättöm|miehittämätön/i.test(text);
function classify(s) {
  if (/aukioloa|poliisiaseman|poliisipäällik|huutokau|liikenteenvalvonta[a ]|poliisi (?:rekrytoi|muistuttaa|valvoo|vierailee)|valvontamaraton/i.test(s)) return null;
  if (/ei epäile (?:henki)?rikos/i.test(s)) return "danger";
  if (isDrone(s) || /ilmatila|ilma-alus|ohju[sk]|ilmailurajoit|lentokielto/i.test(s)) return "air";
  if (/tulipalo|tulessa|paloi\b|rakennuspalo|maastopalo|metsäpalo|autopalo|palonsy|palama|tulen irti|tuhopol|huoneistopalo/i.test(s)) return "fire";
  if (/kolari|suojatieonnettom|liikenneonnettom|ulosajo|suistui|jalankulkij|törmä|ylinopeu|tieltä|auton alle|junan alle|liikenneriko|ratti(j|r)|huumekusk|liikenneturvallisuud|ajokiell|liikenne poikki/i.test(s)) return "traffic";
  if (/rikos|rikok|murha|murto|murro|murtaud|varkau|varastet|anast|väkival|surma|puukot|ampu[mij]|ryöst|pahoinpit|tappo|tappoa|tapon|tappel|huumau|petos|petok|huija|näpist|kiinniot|seksuaali|vahingonte|vangit|vangitt|uhkail|ilkival|epäil|räjäytettiin|poliisi tutkii/i.test(s)) return "crime";
  if (/onnettom|vaaratil|kadon|kadoks|etsint|katoami|löytynyt|räjäh|räjäyt|eristys|varoittaa|vaaraa|poliisioperaatio|poliisitehtäv|poliisilla on|tapaturm|meneht|loukkaant|hukkui|kuolema|kuoli|romaht|romahd|pelast|ammus/i.test(s)) return "danger";
  return null;
}
function decode(s) {
  return s.replace(/<!\[CDATA\[([\s\S]*?)\]\]>/g, "$1").replace(/<[^<>]+>/g, " ").replace(/&(?:[a-z]+|#\d+|#x[\da-f]+);/gi, (m) => {
    const table = { "&amp;": "&", "&lt;": "<", "&gt;": ">", "&quot;": '"', "&apos;": "'", "&nbsp;": " " };
    if (m.startsWith("&#")) {
      const n = m[2] === "x" ? parseInt(m.slice(3), 16) : parseInt(m.slice(2));
      return n > 0 && n < 1114112 ? String.fromCodePoint(n) : "";
    }
    return table[m] || " ";
  }).replace(/\s+/g, " ").trim();
}
const parseTag = (entry, key) => decode(entry.split("<" + key + ">")[1]?.split("</" + key + ">")[0] || "");
function parsePolice(xml, now) {
  if (!xml.includes("<rss") || !xml.includes("<item>")) throw Error("Poliisin sy\xF6tett\xE4 ei saatu");
  const out = [];
  const seen = new Set(linked);
  for (const item of xml.split("<item>").slice(1, 151)) {
    const title = parseTag(item, "title"), url = parseTag(item, "link"), time = Date.parse(parseTag(item, "pubDate"));
    if (!/^https:\/\/poliisi\.fi\/-\/[\w%.-]+\/?$/.test(url) || seen.has(url) || !Number.isFinite(time) || time > now + 3e5 || time < now - 31 * 864e5) continue;
    const loc = locate(title), type = classify(title);
    if (!type || !loc) continue;
    seen.add(url);
    const desc = parseTag(item, "description");
    out.push({
      id: "p-" + url.split("/").pop(),
      title,
      city: loc.name,
      lat: loc.lat,
      lng: loc.lng,
      type,
      source: "Poliisi",
      url,
      time: new Date(time).toISOString(),
      body: desc !== title ? desc.slice(0, 480) : "",
      accuracy: "city",
      drone: isDrone(title)
    });
  }
  return out;
}
function policeLead(text) {
  const lead = text.match(/<meta\s+property="og:description"\s+content="([^"]+)"/i)?.[1];
  if (!lead) return "";
  return decode(lead).replace(/\b[A-Za-zÀ-ž-]+(?:tie|katu|kuja|polku|raitti|väylä|kaari|ranta|rinne|aukio)\s+\d+[\w –-]*?(?=\s|\.|,|$)/gi, "").replace(/\s+/g, " ").slice(0, 520);
}
function coordinates(raw, level = 0) {
  if (!Array.isArray(raw) || level > 5) return [];
  if (typeof raw[0] === "number" && typeof raw[1] === "number") return [raw];
  return raw.flatMap((c) => coordinates(c, level + 1));
}
function parseTraffic(data, now) {
  if (!Array.isArray(data?.features)) throw Error("Liikennetietoja ei saatu");
  const out = [];
  for (const feature of data.features.slice(0, 300)) {
    const p = feature.properties, g = feature.geometry;
    const a = p?.announcements?.find((a2) => a2.language === "fi");
    if (!a || !g || !p.situationId) continue;
    const end = a.timeAndDuration?.endTime, start = a.timeAndDuration?.startTime;
    const time = Date.parse(p.versionTime || p.releaseTime);
    if (!Number.isFinite(time) || time > now + 3e5 || end && Date.parse(end) <= now || start && Date.parse(start) > now) continue;
    const loc = a.locationDetails?.roadAddressLocation?.primaryPoint;
    const area = g.type.includes("Polygon");
    const points = coordinates(g.coordinates);
    if (!points.length) continue;
    let [lng, lat] = points[Math.floor(points.length / 2)];
    if (area) {
      let x = 0, y = 0;
      for (const pt of points) {
        x += pt[0];
        y += pt[1];
      }
      lng = x / points.length;
      lat = y / points.length;
    }
    if (!(lat >= 59.3 && lat <= 70.3 && lng > 18 && lng < 32)) continue;
    const desc = a.location?.description || "";
    const city = loc?.municipality || desc.split(/[.\n]/)[0]?.trim().slice(0, 48);
    if (!city) continue;
    const reasons = a.features?.map((x) => x.name).filter(Boolean) || [];
    const title = reasons[0] || a.title.split(".")[0] || "Liikennetiedote";
    const body = [desc, ...reasons.slice(1), a.comment].filter(Boolean).join("\n");
    out.push({
      id: "t-" + p.situationId,
      type: /liukas|ajokeli|myrsky|tulva|lumipyry/i.test(title) ? "danger" : "traffic",
      title,
      city,
      lat,
      lng,
      body,
      accuracy: area ? "area" : g.type === "Point" ? "point" : "road",
      time: new Date(time).toISOString(),
      end: end && Number.isFinite(Date.parse(end)) ? end : void 0,
      source: "Fintraffic",
      url: "https://liikennetilanne.fintraffic.fi/"
    });
  }
  return out;
}
function readFeed(source, raw, now) {
  const data = source === "Poliisi" ? parsePolice(raw, now) : parseTraffic(JSON.parse(raw), now);
  return JSON.stringify(data);
}
