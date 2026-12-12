import AppKit
let w: CGFloat = 1440, h: CGFloat = 1040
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
text("COMMUTEPEEK / ENTWURF 03",64,42,13,0x626B79,.semibold)
text("Ein Blick. Zwei Ziele.",64,76,38,0x1C2531,.bold)
text("macOS Widgets · Systemschrift & SF Symbols · Beispieldaten",66,132,16,0x626B79)
text("MITTEL · ZWEI ZIELE",64,204,12,0x626B79,.semibold)
func medium(_ x:CGFloat,_ y:CGFloat,_ dark:Bool=false,_ stale:Bool=false,_ current:Bool=false) {
 let fg:UInt32=dark ? 0xF5F5F7:0x202124; let sub:UInt32=dark ? 0xB4BAC5:0x626874
 box(x,y,358,170,dark ? 0x242932:0xFAFBFD)
 text("Deine Wege",x+16,y+13,13,sub,.semibold)
 symbol("car.fill",x+16,y+48,20,dark ? 0x81B7FF:0x2475CE)
 text("Büro",x+47,y+44,17,fg,.semibold);text(current ? "Ab aktuellem Ort" : "Ab Zuhause",x+47,y+67,11,sub)
 if dark { text("1 Std. 12 Min.",x+185,y+47,22,fg,.semibold) } else { text("28",x+241,y+40,30,fg,.semibold);text("Min.",x+311,y+57,12,sub) }
 box(x+16,y+92,326,1,dark ? 0x444A54:0xE2E5EA,0)
 symbol("tram.fill",x+16,y+105,20,dark ? 0x81B7FF:0x2475CE)
 text("Zuhause",x+47,y+100,17,fg,.semibold);text(current ? "Ab aktuellem Ort" : "Ab Büro",x+47,y+123,11,sub)
 if dark { text("2 Std. 5 Min.",x+195,y+103,22,fg,.semibold) } else { text("42",x+241,y+96,30,fg,.semibold);text("Min.",x+311,y+113,12,sub) }
 if stale {symbol("clock.badge.exclamationmark",x+16,y+148,12,sub)}
 text(stale ? "Stand 16:20 · Veraltet" : "Stand 16:42",x+(stale ? 34:16),y+147,10,sub)
}
medium(64,232); text("Hell · Fahrzeiten zuerst",64,416,13,0x626B79)
medium(464,232,true);text("Dunkel · Ab 60 Minuten: Stunden + Minuten",464,416,13,0x626B79)
text("KLEIN · EIN ZIEL",64,492,12,0x626B79,.semibold)
box(64,520,170,170,0xFAFBFD)
symbol("car.fill",80,536,21,0x2475CE);text("Büro",110,537,15,0x202124,.semibold)
text("28",80,567,50,0x202124,.semibold);text("min",146,602,14,0x626874)
text("Ab Zuhause",80,636,12,0x626874);text("Stand 16:42",80,663,10,0x626874)
text("Ein gewähltes Ziel",64,708,13,0x626B79)
text("DATENALTER · EXPLIZIT",296,492,12,0x626B79,.semibold)
medium(296,520,false,true)
text("Vorherige Schätzung klar gekennzeichnet",296,708,13,0x626B79)
text("OHNE FESTEN STARTPUNKT",64,778,12,0x626B79,.semibold)
medium(64,806,false,false,true)
text("KLEIN · LÄNGERE FAHRT",464,778,12,0x626B79,.semibold)
box(464,806,170,170,0xFAFBFD)
symbol("car.fill",480,822,21,0x2475CE);text("Büro",510,823,15,0x202124,.semibold)
text("1",480,860,36,0x202124,.semibold);text("Std.",505,879,12,0x626874)
text("12",546,860,36,0x202124,.semibold);text("Min.",592,879,12,0x626874)
text("Ab aktuellem Ort",480,927,12,0x626874);text("Stand 16:42",480,949,10,0x626874)
text("MENÜLEISTE · ALLE ZIELE",915,204,12,0x626B79,.semibold)
box(915,232,451,36,0xDBDFE7,10);symbol("car.fill",1178,240,18,0x202124);text("28 min",1205,240,13,0x202124,.medium);text("16:44",1308,240,13,0x202124)
box(984,281,382,430,0xFAFBFD,16)
text("CommutePeek",1004,300,17,0x202124,.semibold);symbol("arrow.clockwise",1325,303,17,0x626874)
text("Stand 16:42",1004,328,11,0x626874)
func row(_ yy:CGFloat,_ name:String,_ mode:String,_ origin:String,_ time:String){symbol(mode,1004,yy+4,20,0x2475CE);text(name,1037,yy,16,0x202124,.semibold);text(origin,1037,yy+24,12,0x626874);text(time,1195,yy+6,18,0x202124,.medium);text("›",1337,yy+7,17,0x9298A2)}
row(367,"Büro","car.fill","Ab aktuellem Ort","28 Min.")
box(1004,423,342,1,0xE2E5EA,0)
row(442,"Zuhause","tram.fill","Ab aktuellem Ort","1 Std. 12 Min.")
box(1004,498,342,1,0xE2E5EA,0)
text("Ziel auswählen → Route in Apple Karten",1004,519,12,0x626874)
box(1004,559,342,1,0xE2E5EA,0)
text("Ziele bearbeiten …",1004,582,14,0x2475CE);text("Einstellungen …",1004,621,14,0x202124);box(1004,655,342,1,0xE2E5EA,0);text("CommutePeek beenden",1004,671,14,0x202124)
text("Bis zu fünf Ziele · Eine Favoritenzeit in der Leiste",915,735,13,0x626B79)
text("GESTALTUNGSPRINZIP",915,819,12,0x626B79,.semibold)
text("Ruhige Fläche. Klare Zahlen.",915,850,23,0x202124,.semibold)
text("Startpunkt optional → aktueller Ort.",915,889,15,0x626874)
text("60 Min. → 1 Std. 0 Min. · 72 Min. → 1 Std. 12 Min.",915,916,13,0x626874)
text("Visuelle Studie · Größen und Systemtönung im nativen Widget prüfen",64,992,12,0x626B79)
img.unlockFocus()
let rep=NSBitmapImageRep(data:img.tiffRepresentation!)!
try! rep.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:CommandLine.arguments[1]))
