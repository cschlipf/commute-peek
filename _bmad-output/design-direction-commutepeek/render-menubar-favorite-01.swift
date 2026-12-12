import AppKit
let w: CGFloat = 1080, h: CGFloat = 760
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
func row(_ yy:CGFloat,_ name:String,_ mode:String,_ origin:String,_ time:String,_ favorite:Bool){symbol(mode,1004,yy+4,20,0x2475CE);text(name,1037,yy,16,0x202124,.semibold);text(origin,1037,yy+24,12,0x626874);text(time,1180,yy+6,18,0x202124,.medium);symbol(favorite ? "star.fill" : "star",1325,yy+8,19,favorite ? 0x2475CE : 0x626874)}
box(0,0,w,h,0xECEEF2,0)
text("MENÜLEISTENZIEL DIREKT UMSCHALTEN",48,30,13,0x626B79,.semibold)
text("Ein Klick auf den Stern.",48,61,32,0x202124,.bold)
text("Büro ausgewählt",48,120,15,0x202124,.semibold)
text("Nach Klick auf den Stern bei Zuhause",585,120,15,0x202124,.semibold)
ctx.saveGState();ctx.translateBy(x:-867,y:-65)

box(915,232,451,36,0xDBDFE7,10);symbol("car.fill",1178,240,18,0x202124);text("28 Min.",1205,240,13,0x202124,.medium);text("16:44",1308,240,13,0x202124)
box(984,281,382,379,0xFAFBFD,16)
text("CommutePeek",1004,300,17,0x202124,.semibold);symbol("arrow.clockwise",1325,303,17,0x626874)
text("Stand 16:42",1004,328,11,0x626874)

row(367,"Büro","car.fill","Ab aktuellem Ort","28 Min.",true)
box(1004,423,342,1,0xE2E5EA,0)
row(442,"Zuhause","tram.fill","Ab aktuellem Ort","1 Std. 12 Min.",false)
box(1004,498,342,1,0xE2E5EA,0)


text("Ziele bearbeiten …",1004,527,14,0x2475CE);text("Einstellungen …",1004,566,14,0x202124);box(1004,600,342,1,0xE2E5EA,0);text("CommutePeek beenden",1004,620,14,0x202124)


ctx.restoreGState()
ctx.saveGState();ctx.translateBy(x:-330,y:-65)

box(915,232,451,36,0xDBDFE7,10);symbol("tram.fill",1178,240,18,0x202124);text("1 Std. 12 Min.",1205,240,13,0x202124,.medium);text("16:44",1308,240,13,0x202124)
box(984,281,382,379,0xFAFBFD,16)
text("CommutePeek",1004,300,17,0x202124,.semibold);symbol("arrow.clockwise",1325,303,17,0x626874)
text("Stand 16:42",1004,328,11,0x626874)

row(367,"Büro","car.fill","Ab aktuellem Ort","28 Min.",false)
box(1004,423,342,1,0xE2E5EA,0)
row(442,"Zuhause","tram.fill","Ab aktuellem Ort","1 Std. 12 Min.",true)
box(1004,498,342,1,0xE2E5EA,0)


text("Ziele bearbeiten …",1004,527,14,0x2475CE);text("Einstellungen …",1004,566,14,0x202124);box(1004,600,342,1,0xE2E5EA,0);text("CommutePeek beenden",1004,620,14,0x202124)


ctx.restoreGState()
text("Gefüllter Stern: aktuelles Menüleistenziel. Konturstern: anderes Ziel auswählen.",48,655,15,0x202124)
text("Der Klick auf den Stern wechselt nur die Auswahl; der Rest der Zeile öffnet Apple Karten.",48,690,14,0x626874)
text("Statische Interaktionsstudie · Beispieldaten",48,730,12,0x626B79)
img.unlockFocus()
let rep=NSBitmapImageRep(data:img.tiffRepresentation!)!
try! rep.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:CommandLine.arguments[1]))
