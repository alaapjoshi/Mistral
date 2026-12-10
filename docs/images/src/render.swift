import AppKit

let output = URL(fileURLWithPath: CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : FileManager.default.currentDirectoryPath, isDirectory:true)
func color(_ n:UInt32)->NSColor {NSColor(red:CGFloat((n>>16)&255)/255,green:CGFloat((n>>8)&255)/255,blue:CGFloat(n&255)/255,alpha:1)}
let bg=color(0x0F172A), card=color(0x1E293B), fg=color(0xF8FAFC), muted=color(0x94A3B8), accent=color(0x38BDF8)
var H:CGFloat=0
func rect(_ x:CGFloat,_ y:CGFloat,_ w:CGFloat,_ h:CGFloat)->NSRect {NSRect(x:x,y:H-y-h,width:w,height:h)}
func box(_ x:CGFloat,_ y:CGFloat,_ w:CGFloat,_ h:CGFloat) {card.setFill();NSBezierPath(roundedRect:rect(x,y,w,h),xRadius:16,yRadius:16).fill()}
func text(_ s:String,_ x:CGFloat,_ y:CGFloat,_ w:CGFloat,_ h:CGFloat,_ size:CGFloat,_ tint:NSColor=fg,_ bold:Bool=false) {
 let p=NSMutableParagraphStyle();p.lineBreakMode = .byWordWrapping;p.lineSpacing=5
 let attrs:[NSAttributedString.Key:Any] = [.font:NSFont.systemFont(ofSize:size,weight:bold ? .bold : .regular),.foregroundColor:tint,.paragraphStyle:p]
 (s as NSString).draw(with:rect(x,y,w,h),options:[.usesLineFragmentOrigin,.usesFontLeading],attributes:attrs)
}
func chip(_ s:String,_ x:CGFloat,_ y:CGFloat,_ w:CGFloat) {box(x,y,w,48);text(s,x+16,y+9,w-32,36,20,accent)}
func step(_ title:String,_ body:String,_ x:CGFloat,_ y:CGFloat,_ w:CGFloat,_ h:CGFloat=220){box(x,y,w,h);text(title,x+26,y+25,w-52,70,29,fg,true);text(body,x+26,y+105,w-52,h-120,23,muted)}
func render(_ name:String,_ width:Int,_ height:Int,_ draw:()->Void) {
 H=CGFloat(height)
 let rep=NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:width*2,pixelsHigh:height*2,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
 rep.size=NSSize(width:width,height:height)
 let context=NSGraphicsContext(bitmapImageRep:rep)!
 NSGraphicsContext.saveGraphicsState();NSGraphicsContext.current=context
 bg.setFill();NSRect(x:0,y:0,width:width,height:height).fill()
 draw()
 NSGraphicsContext.restoreGraphicsState()
 try! rep.representation(using:.png,properties:[:])!.write(to:output.appendingPathComponent(name+".png"))
 print("Rendered \(name): \(width*2)x\(height*2)")
}
render("cover",1280,640){
 text("IOS ART PROTOTYPE",64,64,650,30,17,accent,true)
 text("Mistral",64,118,650,100,72,fg,true)
 text("Draw, browse artwork,\nand explore image effects.",64,235,630,95,28,muted)
 chip("SwiftUI",64,365,130);chip("Core ML",208,365,145);chip("Firebase",367,365,147)
 box(750,64,466,438)
 text("IMPLEMENTATION MAP",786,94,394,30,17,accent,true)
 text("Canvas → Cloud",786,153,394,48,32,fg,true)
 text("Freehand drawing\nFirebase image gallery",786,215,394,75,24,muted)
 text("Photo → Effect",786,323,394,48,32,fg,true)
 text("Mosaic style transfer\nBackground processing",786,383,394,75,24,muted)
 text("Alaap Joshi · Code architecture illustration",64,550,1120,32,18,muted)
}
render("cover-linkedin",1200,627){
 text("IOS ART PROTOTYPE",64,64,1072,30,17,accent,true)
 text("Mistral",64,117,1072,100,72,fg,true)
 text("Drawing, shared artwork, and on-device image effects.",64,235,1072,72,28,muted)
 box(64,340,522,146);box(614,340,522,146)
 text("SwiftUI canvas",94,365,462,48,30,fg,true)
 text("Color and brush controls",94,420,462,48,24,muted)
 text("Core ML + Vision",644,365,462,48,30,fg,true)
 text("Mosaic photo processing",644,420,462,48,24,muted)
 text("Alaap Joshi · Code architecture illustration",64,537,1072,32,18,muted)
}
render("gallery-1",1600,1000){
 text("IMPLEMENTATION DIAGRAM · DRAWING + STORAGE",64,64,1472,30,17,accent,true)
 text("From strokes to shared images",64,120,1472,110,66,fg,true)
 text("The canvas and gallery connect through Firebase Storage.",64,245,1472,75,28,muted)
 let w:CGFloat=326
 step("01 · Draw","SwiftUI Canvas stores colored strokes in view state.",64,397,w,270)
 step("02 · Capture","The upload action captures the current screen as JPEG.",446,397,w,270)
 step("03 · Store","Firebase saves the image under images/ with a UUID filename.",828,397,w,270)
 step("04 · Browse","The gallery lists image URLs from that same storage prefix.",1210,397,w,270)
 for x:CGFloat in [402,784,1166] {text("→",x,500,40,65,38,accent)}
 text("Prototype limitation: app author names and engagement counts are generated placeholders.",64,722,1472,90,24,muted)
 text("Alaap Joshi · Mistral · Architecture illustration, not an app screenshot",64,910,1472,32,18,muted)
}
render("gallery-2",1600,1000){
 text("IMPLEMENTATION DIAGRAM · IMAGE PROCESSING",64,64,1472,30,17,accent,true)
 text("Two paths for image effects",64,120,1472,110,66,fg,true)
 text("Separate tabs connect native image inputs to processing pipelines.",64,245,1472,75,28,muted)
 let w:CGFloat=450
 step("Camera photo","UIImagePickerController",64,365,w)
 step("Vision + Core ML","Bundled mosaic style-transfer model",575,365,w)
 step("Stylized image","Pixel buffer converted to a displayed UIImage",1086,365,w)
 step("Photo library","Select a local image",64,620,w)
 step("BackgroundRemoval","Remove the selected image's background",575,620,w)
 step("White silhouette","Core Image applies the white-color filter",1086,620,w)
 for y:CGFloat in [447,702] {for x:CGFloat in [529,1040] {text("→",x,y,40,65,38,accent)}}
 text("Alaap Joshi · Mistral · Architecture illustration, not measured model output",64,910,1472,32,18,muted)
}
