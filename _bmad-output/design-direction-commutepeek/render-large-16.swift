import AppKit
let w: CGFloat = 1422, h: CGFloat = 1030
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
text("COMMUTEPEEK / LARGE WIDGET · DESIGN 16",48,32,13,0x626B79,.semibold)
text("All your routes. One widget.",48,69,36,0x202124,.bold)
text("Small · 1 route     Medium · 2 routes     Large · All saved routes, up to 5",48,125,16,0x626B79)
text("LIGHT · ALL FIVE ROUTES",48,185,12,0x626B79,.semibold)
text("DARK · SAME HIERARCHY",532,185,12,0x626B79,.semibold)
text("MIXED STATES · EACH ROUTE IS INDEPENDENT",1016,185,12,0x626B79,.semibold)
struct Row {
 let name:String, origin:String, duration:String, mode:String, trend:String?, status:String, failed:Bool
}
let normal:[Row] = [
 Row(name:"Office",origin:"From Home",duration:"28 min",mode:"car.fill",trend:"arrow.up",status:"Updated 4:42 PM",failed:false),
 Row(name:"Home",origin:"From Office at 4:48 PM",duration:"42 min",mode:"tram.fill",trend:"arrow.down",status:"Updated 4:42 PM",failed:false),
 Row(name:"Library",origin:"From here",duration:"1 hr 12 min",mode:"car.fill",trend:"arrow.down",status:"Updated 4:42 PM",failed:false),
 Row(name:"Station",origin:"From here at 4:51 PM",duration:"12 min",mode:"tram.fill",trend:"arrow.right",status:"Updated 4:42 PM",failed:false),
 Row(name:"Gym",origin:"From Home",duration:"22 min",mode:"car.fill",trend:"arrow.right",status:"Updated 4:42 PM",failed:false)
]
let mixed:[Row] = [
 Row(name:"Office",origin:"From Home",duration:"Last: 28 min",mode:"car.fill",trend:nil,status:"Update failed · Last success 4:20 PM · Not current",failed:true),
 normal[1],
 Row(name:"Library",origin:"From here",duration:"Unavailable",mode:"car.fill",trend:nil,status:"Location unavailable · No previous estimate",failed:true),
 Row(name:"Station",origin:"From here · Departure unavailable",duration:"12 min",mode:"tram.fill",trend:nil,status:"Updated 4:42 PM",failed:false),
 Row(name:"Gym",origin:"From Home",duration:"Calculating…",mode:"car.fill",trend:nil,status:"No estimate yet",failed:false)
]
func large(_ x:CGFloat,_ y:CGFloat,_ rows:[Row],_ dark:Bool=false) {
 let fg:UInt32=dark ? 0xF5F5F7:0x202124
 let sub:UInt32=dark ? 0xB4BAC5:0x626874
 let blue:UInt32=dark ? 0x81B7FF:0x2475CE
 box(x,y,358,382,dark ? 0x242932:0xFAFBFD)
 text("CommutePeek",x+16,y+15,13,sub,.semibold)
 text("5 routes",x+290,y+16,11,sub)
 for (i,row) in rows.enumerated() {
  let yy=y+49+CGFloat(i)*62
  symbol(row.mode,x+16,yy+3,18,blue)
  text(row.name,x+44,yy,16,fg,.semibold)
  let valueSize:CGFloat=row.duration.count>10 ? 16:18
  let width=(row.duration as NSString).size(withAttributes:[.font:NSFont.systemFont(ofSize:valueSize,weight:.semibold)]).width
  let right=x+(row.trend == nil ? 342:318)
  text(row.duration,right-width,yy+1,valueSize,row.failed ? sub:fg,.semibold)
  if let t=row.trend {
   let tint:UInt32 = row.mode == "car.fill" ? (t == "arrow.up" ? (dark ? 0xFFB36B:0xA64B00) : (t == "arrow.down" ? (dark ? 0x7BD69A:0x237A42):sub)):sub
   symbol(t,x+326,yy+5,14,tint)
  }
  text(row.origin,x+44,yy+23,11,sub)
  text(row.status,x+44,yy+40,10,row.failed ? (dark ? 0xFFB36B:0xA64B00):sub)
  if i<rows.count-1 {box(x+16,yy+58,326,1,dark ? 0x444A54:0xE2E5EA,0)}
 }
}
large(48,216,normal)
large(532,216,normal,true)
large(1016,216,mixed)
text("Saved route order · One Maps link per valid row",48,619,13,0x626B79)
text("Driving: orange / green trend · Transit: neutral",532,619,13,0x626B79)
text("Failed rows retain only a comparable last success",1016,619,12,0x626B79)
box(48,684,1326,270,0xFAFBFD,16)
text("HOW LARGE BEHAVES",72,708,13,0x626B79,.semibold)
text("All routes, automatically",72,750,20,0x202124,.semibold)
text("No five-slot setup. Uses the order from Routes.",72,789,14,0x626874)
text("Reorder or remove a route in the app; the list follows.",72,817,14,0x626874)
text("Fewer than five routes? Show only saved routes.",72,845,14,0x626874)
text("No routes? Show a quiet “No saved routes” state.",72,873,14,0x626874)
text("A clear, consistent glance",752,750,20,0x202124,.semibold)
text("Origin and transit departure stay on one line.",752,789,14,0x626874)
text("Hours + minutes from 60 min. Duration starts at departure.",752,817,14,0x626874)
text("Errors keep the last-success time; no trend or old departure.",752,845,14,0x626874)
text("No stars, edit controls, refresh buttons, or scrolling.",752,873,14,0x626874)
text("Same CommutePeek picker entry · Small / Medium / Large",72,920,14,0x2475CE,.medium)
text("Static design · Sample data · Illustrative 358 × 382 pt canvas; native WidgetKit sizing and tint still need verification",48,991,12,0x626B79)

img.unlockFocus()
let rep=NSBitmapImageRep(data:img.tiffRepresentation!)!
try! rep.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:CommandLine.arguments[1]))
