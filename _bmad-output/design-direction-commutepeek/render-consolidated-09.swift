import AppKit
let w: CGFloat = 1440, h: CGFloat = 2100
let img = NSImage(size:NSSize(width:w,height:h))
img.lockFocus()
let ctx = NSGraphicsContext.current!.cgContext
ctx.translateBy(x:0,y:h); ctx.scaleBy(x:1,y:-1)
func color(_ hex:UInt32)->NSColor { NSColor(srgbRed:CGFloat((hex>>16)&255)/255,green:CGFloat((hex>>8)&255)/255,blue:CGFloat(hex&255)/255,alpha:1) }
func box(_ x:CGFloat,_ y:CGFloat,_ ww:CGFloat,_ hh:CGFloat,_ c:UInt32,_ r:CGFloat=24) { color(c).setFill(); NSBezierPath(roundedRect:NSRect(x:x,y:y,width:ww,height:hh),xRadius:r,yRadius:r).fill() }
func text(_ s:String,_ x:CGFloat,_ y:CGFloat,_ size:CGFloat,_ c:UInt32=0x202124,_ weight:NSFont.Weight = .regular) {
 let a:[NSAttributedString.Key:Any] = [.font:NSFont.systemFont(ofSize:size,weight:weight),.foregroundColor:color(c)]
 let st = NSAttributedString(string:s,attributes:a); let sz=st.size()
 ctx.saveGState();ctx.translateBy(x:x,y:y+sz.height);ctx.scaleBy(x:1,y:-1);st.draw(at:NSPoint(x:0,y:0));ctx.restoreGState()
}
func symbol(_ name:String,_ x:CGFloat,_ y:CGFloat,_ size:CGFloat,_ c:UInt32) {
 guard let im=NSImage(systemSymbolName:name,accessibilityDescription:nil)?.withSymbolConfiguration(.init(pointSize:size,weight:.medium)) else{return}
 let tinted=NSImage(size:im.size); tinted.lockFocus();color(c).set();im.draw(at:.zero,from:.zero,operation:.sourceOver,fraction:1);NSRect(origin:.zero,size:im.size).fill(using:.sourceIn);tinted.unlockFocus()
 ctx.saveGState();ctx.translateBy(x:x,y:y+size);ctx.scaleBy(x:1,y:-1);tinted.draw(in:NSRect(x:0,y:0,width:size,height:size));ctx.restoreGState()
}
box(0,0,w,h,0xECEEF2,0)
text("COMMUTEPEEK / GESAMTENTWURF 09 · ÖPNV",64,42,13,0x626B79,.semibold)
text("Deine Wege. Auf einen Blick.",64,76,38,0x1C2531,.bold)
text("Widgets, Menüleiste und Zieleinrichtung · Mit Trend und ÖPNV-Losgehzeit · Beispieldaten",66,132,16,0x626B79)
text("MITTEL · ZWEI ZIELE",64,204,12,0x626B79,.semibold)
func medium(_ x:CGFloat,_ y:CGFloat,_ dark:Bool=false,_ stale:Bool=false,_ current:Bool=false) {
 let fg:UInt32=dark ? 0xF5F5F7:0x202124; let sub:UInt32=dark ? 0xB4BAC5:0x626874
 box(x,y,358,170,dark ? 0x242932:0xFAFBFD)
 text("Deine Wege",x+16,y+13,13,sub,.semibold)
 symbol("car.fill",x+16,y+48,20,dark ? 0x81B7FF:0x2475CE)
 text("Büro",x+47,y+44,17,fg,.semibold);text(current ? "Ab aktuellem Ort" : "Ab Zuhause",x+47,y+67,11,sub)
 if dark { text("1 Std. 12 Min.",x+172,y+47,20,fg,.semibold) } else { text("28",x+215,y+40,30,fg,.semibold);text("Min.",x+273,y+57,12,sub) }
 box(x+16,y+92,326,1,dark ? 0x444A54:0xE2E5EA,0)
 symbol("tram.fill",x+16,y+105,20,dark ? 0x81B7FF:0x2475CE)
 text("Zuhause",x+47,y+100,17,fg,.semibold);text(current ? "Ab aktuellem Ort" : "Ab Büro",x+47,y+120,10,sub);text(stale ? "Losgehzeit veraltet" : "Losgehen um 16:48",x+47,y+133,10,sub)
 if dark { text("2 Std. 5 Min.",x+180,y+103,20,fg,.semibold) } else { text("42",x+215,y+96,30,fg,.semibold);text("Min.",x+273,y+113,12,sub) }
 if !stale { symbol("arrow.up",x+325,y+53,15,dark ? 0xFFB36B : 0xA64B00);symbol("arrow.down",x+325,y+109,15,sub) }
 if stale {symbol("clock.badge.exclamationmark",x+16,y+148,12,sub)}
 text(stale ? "Stand 16:20 · Veraltet" : "Stand 16:42",x+(stale ? 34:16),y+147,10,sub)
}
medium(64,232); text("Hell · Fahrzeiten zuerst",64,416,13,0x626B79)
medium(464,232,true);text("Dunkel · Ab 60 Minuten: Stunden + Minuten",464,416,13,0x626B79)
text("KLEIN · EIN ZIEL",64,492,12,0x626B79,.semibold)
box(64,520,170,170,0xFAFBFD)
symbol("car.fill",80,536,21,0x2475CE);text("Büro",110,537,15,0x202124,.semibold)
text("28",80,567,50,0x202124,.semibold);text("Min.",146,602,14,0x626874);symbol("arrow.down",195,585,17,0x237A42)
text("Ab Zuhause",80,636,12,0x626874);text("Stand 16:42",80,663,10,0x626874)
text("Auto · Kürzer geworden",64,708,13,0x626B79)
text("DATENALTER · EXPLIZIT",296,492,12,0x626B79,.semibold)
medium(296,520,false,true)
text("Veraltet: vorherige Schätzung, kein Trendpfeil",296,708,13,0x626B79)
text("OHNE FESTEN STARTPUNKT",64,778,12,0x626B79,.semibold)
medium(64,806,false,false,true)
text("KLEIN · ÖPNV MIT LOSGEHZEIT",464,778,12,0x626B79,.semibold)
box(464,806,170,170,0xFAFBFD)
symbol("tram.fill",480,822,21,0x2475CE);text("Zuhause",510,823,15,0x202124,.semibold)
text("1",480,860,36,0x202124,.semibold);text("Std.",505,879,12,0x626874)
text("12",546,860,36,0x202124,.semibold);text("Min.",592,879,12,0x626874);symbol("arrow.right",606,826,12,0x626874)
text("Losgehen um 16:48",480,911,12,0x202124,.medium);text("Ab aktuellem Ort",480,931,11,0x626874);text("Stand 16:42",480,949,10,0x626874)
text("MENÜLEISTE · ALLE ZIELE",915,204,12,0x626B79,.semibold)
box(915,232,451,36,0xDBDFE7,10);symbol("car.fill",1178,240,18,0x202124);text("28 Min.",1205,240,13,0x202124,.medium);symbol("arrow.up",1285,243,13,0xA64B00);text("16:44",1308,240,13,0x202124)
box(984,281,382,399,0xFAFBFD,16)
text("CommutePeek",1004,300,17,0x202124,.semibold);symbol("arrow.clockwise",1325,303,17,0x626874)
text("Stand 16:42",1004,328,11,0x626874)
func row(_ yy:CGFloat,_ name:String,_ mode:String,_ origin:String,_ time:String,_ favorite:Bool){symbol(mode,1004,yy+4,20,0x2475CE);text(name,1037,yy,16,0x202124,.semibold);text(origin,1037,yy+24,12,0x626874);if mode == "tram.fill" { text("Losgehen um 16:48",1037,yy+44,12,0x202124,.medium) };text(time,1170,yy+6,17,0x202124,.medium);symbol(name == "Büro" ? "arrow.up" : "arrow.down",1298,yy+10,14,mode == "car.fill" ? 0xA64B00 : 0x626874);symbol(favorite ? "star.fill" : "star",1325,yy+8,19,favorite ? 0x2475CE : 0x626874)}
row(367,"Büro","car.fill","Ab aktuellem Ort","28 Min.",true)
box(1004,423,342,1,0xE2E5EA,0)
row(442,"Zuhause","tram.fill","Ab aktuellem Ort","1 Std. 12 Min.",false)
box(1004,518,342,1,0xE2E5EA,0)


text("Ziele bearbeiten …",1004,547,14,0x2475CE);text("Einstellungen …",1004,586,14,0x202124);box(1004,620,342,1,0xE2E5EA,0);text("CommutePeek beenden",1004,640,14,0x202124)
text("Stern anklicken → Ziel in der Menüleiste wechseln",915,735,13,0x626B79)
text("GESTALTUNGSPRINZIP",915,819,12,0x626B79,.semibold)
text("Auto",915,850,17,0x202124,.semibold);text("↑ länger",975,850,17,0xA64B00,.semibold);text("↓ kürzer",1080,850,17,0x237A42,.semibold);text("→ stabil",1190,850,17,0x626874,.semibold)
text("ÖPNV: Losgehzeit inklusive Weg zur Haltestelle.",915,889,14,0x626874)
text("Dauer und Losgehzeit gehören zur selben Verbindung.",915,916,13,0x626874)
text("ZIELE EINRICHTEN",48,1030,14,0x626B79,.semibold)
func panel(_ x:CGFloat,_ y:CGFloat,_ ww:CGFloat,_ hh:CGFloat,_ title:String) {
 box(x,y,ww,hh,0xFAFBFD,16);text(title,x+20,y+20,19,0x202124,.semibold)
}
func field(_ x:CGFloat,_ y:CGFloat,_ ww:CGFloat,_ value:String) {
 box(x,y,ww,40,0xEEF0F4,8);text(value,x+12,y+11,14,0x202124)
}
func button(_ x:CGFloat,_ y:CGFloat,_ ww:CGFloat,_ title:String) {
 box(x,y,ww,36,0x2475CE,8);text(title,x+14,y+9,14,0xFFFFFF,.medium)
}

ctx.saveGState();ctx.translateBy(x:0,y:900)
text("1 · GESPEICHERTE ZIELE",48,179,12,0x626B79,.semibold)
panel(48,207,404,351,"Ziele")
text("1 von 5 Zielen",68,258,12,0x626874)
symbol("car.fill",68,301,20,0x2475CE);text("Büro",102,297,16,0x202124,.semibold)
text("Ab aktuellem Ort",102,324,12,0x626874);text("Bearbeiten",349,310,14,0x2475CE)
box(68,362,364,1,0xE2E5EA,0)
button(68,386,154,"+ Ziel hinzufügen")


text("2 · SUCHEN UND AUSWÄHLEN",500,179,12,0x626B79,.semibold)
panel(500,207,404,351,"Ziel hinzufügen")
text("Ziel suchen",520,259,13,0x626874)
field(520,283,364,"Stadtbibliothek Stuttgart")
symbol("mappin.circle.fill",520,350,24,0x2475CE)
text("Stadtbibliothek am Mailänder Platz",553,345,15,0x202124,.semibold)
text("Mailänder Platz 1 · Stuttgart",553,373,13,0x626874)
box(520,407,364,1,0xE2E5EA,0)

text("Abbrechen",520,515,14,0x2475CE)
text("3 · ANGABEN PRÜFEN",952,179,12,0x626B79,.semibold)
panel(952,207,440,573,"Ziel hinzufügen")
text("Ziel",972,259,13,0x626874)
text("Stadtbibliothek am Mailänder Platz",972,283,16,0x202124,.semibold)
text("Mailänder Platz 1 · Stuttgart",972,311,13,0x626874)
text("Anderes Ziel suchen",972,341,13,0x2475CE)
text("Anzeigename",972,382,13,0x626874)
field(972,405,400,"Bibliothek")
text("Verkehrsmittel",972,467,13,0x626874)
box(972,491,400,38,0xEEF0F4,8);box(975,494,194,32,0xFFFFFF,6)
symbol("car.fill",994,502,17,0x2475CE);text("Auto",1022,502,14)
symbol("tram.fill",1190,502,17,0x626874);text("ÖPNV",1218,502,14)
text("Startpunkt",972,553,13,0x626874)
symbol("largecircle.fill.circle",972,580,18,0x2475CE);text("Aktueller Ort",1000,580,14,0x202124)
symbol("circle",972,615,18,0x626874);text("Fester Startpunkt",1000,615,14,0x202124)

text("Abbrechen",972,730,14,0x2475CE);button(1260,721,112,"Speichern")
text("OPTIONAL · FESTER STARTPUNKT",48,617,12,0x626B79,.semibold)
panel(48,645,404,330,"Startpunkt")
symbol("circle",68,697,18,0x626874);text("Aktueller Ort",96,697,14,0x202124)
symbol("largecircle.fill.circle",68,732,18,0x2475CE);text("Fester Startpunkt",96,732,14,0x202124)
field(96,770,336,"Adresse oder Ort suchen")
symbol("mappin.circle.fill",96,834,22,0x2475CE);text("Zuhause",130,830,15,0x202124,.semibold);text("Ausgewählter Suchtreffer · Beispiel",130,856,12,0x626874)

text("Variante im selben Formular",48,990,12,0x626874)
text("4 · GESPEICHERTE STRECKE",500,617,12,0x626B79,.semibold)
panel(500,645,404,330,"CommutePeek")
text("Stand 16:42",520,696,12,0x626874)
symbol("car.fill",520,741,20,0x2475CE);text("Bibliothek",554,734,16,0x202124,.semibold)
text("Ab aktuellem Ort",554,761,12,0x626874);text("28 Min.",765,744,21,0x202124,.semibold);symbol("arrow.up",864,750,14,0xA64B00)
box(520,806,364,1,0xE2E5EA,0)
text("Ziele bearbeiten …",520,832,14,0x2475CE)
text("Strecke anklicken öffnet Apple Karten.",500,998,13,0x626874)
text("KEINE SUCHERGEBNISSE?",952,831,12,0x626B79,.semibold)
text("Kein Ort gefunden.",952,866,18,0x202124,.semibold)
text("Adresse oder Suchbegriff ändern.",952,899,14,0x626874)
text("Bei Suchfehler: Erneut versuchen anbieten.",952,941,14,0x626874)
text("Standort nicht verfügbar?",952,997,16,0x202124,.semibold)
text("Ziel speichern; Standortzugriff oder festen",952,1028,13,0x626874)
text("Startpunkt für die Berechnung anbieten.",952,1051,13,0x626874)

ctx.restoreGState()
text("Statische Designstudie · Native Größen, Systemtönung und Interaktionen noch zu prüfen",48,2058,12,0x626B79)
img.unlockFocus()
let rep=NSBitmapImageRep(data:img.tiffRepresentation!)!
try! rep.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:CommandLine.arguments[1]))
