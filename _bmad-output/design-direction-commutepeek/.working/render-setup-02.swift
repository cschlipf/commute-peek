import AppKit
let w: CGFloat = 1440, h: CGFloat = 1130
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
text("COMMUTEPEEK / ZIEL EINRICHTEN · ENTWURF 02",48,32,13,0x626B79,.semibold)
text("Ein Ziel hinzufügen.",48,65,36,0x202124,.bold)
text("Vorgeschlagener Ablauf · Alle Orte und Suchtreffer sind Beispieldaten",48,119,15,0x626B79)
func panel(_ x:CGFloat,_ y:CGFloat,_ ww:CGFloat,_ hh:CGFloat,_ title:String) {
 box(x,y,ww,hh,0xFAFBFD,16);text(title,x+20,y+20,19,0x202124,.semibold)
}
func field(_ x:CGFloat,_ y:CGFloat,_ ww:CGFloat,_ value:String) {
 box(x,y,ww,40,0xEEF0F4,8);text(value,x+12,y+11,14,0x202124)
}
func button(_ x:CGFloat,_ y:CGFloat,_ ww:CGFloat,_ title:String) {
 box(x,y,ww,36,0x2475CE,8);text(title,x+14,y+9,14,0xFFFFFF,.medium)
}
text("1 · GESPEICHERTE ZIELE",48,179,12,0x626B79,.semibold)
panel(48,207,404,351,"Ziele")
text("1 von 5 Zielen",68,258,12,0x626874)
symbol("car.fill",68,301,20,0x2475CE);text("Büro",102,297,16,0x202124,.semibold)
text("Ab aktuellem Ort",102,324,12,0x626874);text("Bearbeiten",349,310,13,0x2475CE)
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
text("Ziel",972,259,12,0x626874)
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
text("Ohne festen Startpunkt gilt der aktuelle Ort.",972,661,12,0x626874)
text("Abbrechen",972,730,14,0x2475CE);button(1260,721,112,"Speichern")
text("OPTIONAL · FESTER STARTPUNKT",48,617,12,0x626B79,.semibold)
panel(48,645,404,330,"Startpunkt")
symbol("circle",68,697,18,0x626874);text("Aktueller Ort",96,697,14,0x202124)
symbol("largecircle.fill.circle",68,732,18,0x2475CE);text("Fester Startpunkt",96,732,14,0x202124)
field(96,770,336,"Adresse oder Ort suchen")
symbol("mappin.circle.fill",96,834,22,0x2475CE);text("Zuhause",130,830,15,0x202124,.semibold);text("Ausgewählter Suchtreffer · Beispiel",130,856,12,0x626874)

text("Ausschnitt desselben Formulars",68,927,12,0x626874)
text("4 · GESPEICHERTE STRECKE",500,617,12,0x626B79,.semibold)
panel(500,645,404,330,"CommutePeek")
text("Stand 16:42",520,696,12,0x626874)
symbol("car.fill",520,741,20,0x2475CE);text("Bibliothek",554,734,16,0x202124,.semibold)
text("Ab aktuellem Ort",554,761,12,0x626874);text("28 Min.",779,744,21,0x202124,.semibold)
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
text("Visuelle Ablaufstudie · Noch kein interaktiver Prototyp",48,1088,12,0x626B79)
img.unlockFocus()
let rep=NSBitmapImageRep(data:img.tiffRepresentation!)!
try! rep.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:CommandLine.arguments[1]))
