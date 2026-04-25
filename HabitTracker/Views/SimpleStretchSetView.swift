import SwiftUI
import SwiftData

struct SimpleStretchItem: Identifiable { let id=UUID(); let name,side,icon,tips:String; let durationSec:Int }

struct SimpleStretchSetView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let items:[SimpleStretchItem]=[
        .init(name:"股関節",side:"右",icon:"figure.walk",tips:"膝を90度に曲げ、骨盤を前に押し出す",durationSec:30),
        .init(name:"股関節",side:"左",icon:"figure.walk",tips:"膝を90度に曲げ、骨盤を前に押し出す",durationSec:30),
        .init(name:"ハムストリング",side:"右",icon:"figure.stand",tips:"膝を少し曲げ、背筋を伸ばして前屈",durationSec:30),
        .init(name:"ハムストリング",side:"左",icon:"figure.stand",tips:"膝を少し曲げ、背筋を伸ばして前屈",durationSec:30),
        .init(name:"ふくらはぎ",side:"右",icon:"figure.step.training",tips:"壁を使ってかかとを地面につける",durationSec:30),
        .init(name:"ふくらはぎ",side:"左",icon:"figure.step.training",tips:"壁を使ってかかとを地面につける",durationSec:30),
        .init(name:"体幹ローテーション",side:"右",icon:"figure.core.training",tips:"膝を床につけ、胸を開いて回す",durationSec:30),
        .init(name:"体幹ローテーション",side:"左",icon:"figure.core.training",tips:"膝を床につけ、胸を開いて回す",durationSec:30),
    ]
    @State private var index = 0
    @State private var remaining = 0
    @State private var timer: Timer? = nil
    @State private var isPaused = false
    @State private var totalSeconds = 0
    @State private var isFinished = false
    private var current:SimpleStretchItem?{ index<items.count ? items[index]:nil }
    var body:some View{
        ZStack{
            LinearGradient(colors:[Color(red:0.35,green:0.6,blue:0.5),Color(red:0.15,green:0.35,blue:0.35)],startPoint:.topLeading,endPoint:.bottomTrailing).ignoresSafeArea()
            if isFinished{ completionView } else if let item=current{ activeView(item:item) }
        }.onAppear{ startItem() }.onDisappear{ timer?.invalidate() }
    }
    private func activeView(item:SimpleStretchItem)->some View{
        VStack(spacing:0){
            HStack{
                Button{dismiss()}label:{Image(systemName:"xmark").font(.system(size:18,weight:.semibold)).foregroundColor(.white).padding(10).background(Circle().fill(Color.black.opacity(0.25)))}
                Spacer()
                Text("\(index+1)/\(items.count)").font(.system(size:14,weight:.bold)).foregroundColor(.white).padding(.horizontal,12).padding(.vertical,6).background(Capsule().fill(Color.black.opacity(0.25)))
                Spacer()
                Button{isPaused.toggle()}label:{Image(systemName: (isPaused ? "play.fill" : "pause.fill")).font(.system(size:18,weight:.semibold)).foregroundColor(.white).padding(10).background(Circle().fill(Color.black.opacity(0.25)))}
            }.padding(.horizontal,16).padding(.top,12)
            HStack(spacing:6){
                ForEach(items.indices,id:\.self){i in Capsule().fill(i<index ? Color.white : i==index ? Color.white.opacity(0.8):Color.white.opacity(0.25)).frame(height:4)}
            }.padding(.horizontal,16).padding(.top,16)
            Spacer()
            VStack(spacing:24){
                ZStack{
                    Circle().stroke(Color.white.opacity(0.2),lineWidth:8).frame(width:220,height:220)
                    Circle().trim(from:0,to:progress).stroke(Color.white,style:StrokeStyle(lineWidth:8,lineCap:.round)).frame(width:220,height:220).rotationEffect(.degrees(-90)).animation(.linear(duration:0.5),value:remaining)
                    VStack(spacing:8){
                        Text("\(remaining)").font(.system(size:64,weight:.bold,design:.rounded)).foregroundColor(.white)
                        Text("秒").font(.system(size:16,weight:.medium)).foregroundColor(.white.opacity(0.8))
                    }
                }
                VStack(spacing:6){
                    HStack(spacing:8){
                        Image(systemName:item.icon).font(.system(size:28)).foregroundColor(.white.opacity(0.9))
                        Text(item.name).font(.system(size:24,weight:.bold)).foregroundColor(.white)
                    }
                    Text(item.side).font(.system(size:18,weight:.semibold)).foregroundColor(.white.opacity(0.85)).padding(.horizontal,14).padding(.vertical,4).background(Capsule().fill(Color.white.opacity(0.15)))
                    Text(item.tips).font(.system(size:14)).foregroundColor(.white.opacity(0.7)).multilineTextAlignment(.center).padding(.horizontal,32)
                }
            }
            Spacer()
            HStack(spacing:16){
                Button{previous()}label:{Image(systemName:"backward.fill").font(.system(size:18,weight:.semibold)).foregroundColor(.white.opacity(index>0 ? 1:0.3)).frame(width:56,height:56).background(Circle().fill(Color.black.opacity(0.25)))}.disabled(index==0).buttonStyle(.plain)
                Button{skip()}label:{Text(index==items.count-1 ? "完了":"スキップ").font(.system(size:16,weight:.bold)).foregroundColor(Color(red:0.1,green:0.4,blue:0.35)).frame(maxWidth:.infinity).padding(.vertical,16).background(RoundedRectangle(cornerRadius:14).fill(Color.white)).shadow(color:.black.opacity(0.15),radius:8,y:4)}.buttonStyle(.plain)
                Button{next()}label:{Image(systemName:"forward.fill").font(.system(size:18,weight:.semibold)).foregroundColor(.white).frame(width:56,height:56).background(Circle().fill(Color.black.opacity(0.25)))}.buttonStyle(.plain)
            }.padding(.horizontal,16).padding(.bottom,32)
        }
    }
    private var completionView:some View{
        VStack(spacing:24){
            Spacer()
            Image(systemName:"checkmark.circle.fill").font(.system(size:72)).foregroundColor(.white)
            VStack(spacing:6){
                Text("柔軟セット完了！").font(.system(size:24,weight:.bold)).foregroundColor(.white)
                Text("合計 \(max(1,totalSeconds/60))分 \(totalSeconds%60)秒").font(.system(size:15)).foregroundColor(.white.opacity(0.85))
                Text("8種目 × 30秒").font(.system(size:14,weight:.medium)).foregroundColor(.white.opacity(0.7))
            }
            Spacer()
            Button{saveAndClose()}label:{
                HStack(spacing:8){Image(systemName:"checkmark");Text("記録して閉じる").font(.system(size:17,weight:.bold))}
                .foregroundColor(Color(red:0.1,green:0.4,blue:0.35)).frame(maxWidth:.infinity).padding(.vertical,16).background(RoundedRectangle(cornerRadius:14).fill(Color.white)).shadow(color:.black.opacity(0.15),radius:8,y:4)
            }.buttonStyle(.plain).padding(.horizontal,16).padding(.bottom,40)
        }
    }
    private var progress:Double{
        guard let item=current,item.durationSec>0 else{return 0}
        return Double(item.durationSec-remaining)/Double(item.durationSec)
    }
    private func startItem(){ guard let item=current else{return};remaining=item.durationSec;startTimer() }
    private func startTimer(){ timer?.invalidate();timer=Timer.scheduledTimer(withTimeInterval:1,repeats:true){_ in guard !isPaused else{return};if remaining>0{remaining-=1;totalSeconds+=1}else{advance()}}}
    private func advance(){timer?.invalidate();if index<items.count-1{index+=1;startItem()}else{isFinished=true}}
    private func next(){advance()}
    private func skip(){advance()}
    private func previous(){timer?.invalidate();if index>0{index-=1;startItem()}}
    private func saveAndClose(){
        let minutes=max(1,totalSeconds/60)
        let record=WorkoutRecord(date:Date(),typeRawValue:WorkoutType.stretch.rawValue,duration:minutes,intensityRawValue:WorkoutIntensity.light.rawValue,notes:"簡単柔軟セット \(items.count)種目")
        modelContext.insert(record)
        try?modelContext.save()
        NotificationCenter.default.post(name:.workoutLogged,object:nil,userInfo:["type":WorkoutType.stretch.rawValue,"date":Date()])
        dismiss()
    }
}
