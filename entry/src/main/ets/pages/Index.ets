import { image } from '@kit.ImageKit';
import { common } from '@kit.AbilityKit';
import { textRecognition } from '@kit.CoreVisionKit';

@Entry
@Component
struct Index {
  @State resultText: string = 'รอการกดปุ่มวิเคราะห์...';

  build() {
    Column({ space: 20 }) {
      Text('Huawei AI - Text Recognition')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 40 })

      // ⚠️ อย่าลืมแก้ my_image ให้ตรงกับชื่อไฟล์ในโฟลเดอร์ media
      Image($r('app.media.my_image'))
        .width(300)
        .height(300)
        .objectFit(ImageFit.Contain)
        .backgroundColor('#EEEEEE')
        .borderRadius(10)

      Button('สแกนหาข้อความในภาพ')
        .width(200)
        .height(50)
        .onClick(() => {
          this.detectText();
        })

      Text(this.resultText)
        .fontSize(18)
        .fontColor(Color.Blue)
        .textAlign(TextAlign.Center)
        .padding(15)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F1F3F5')
  }

  async detectText(): Promise<void> {
    this.resultText = 'กำลังเตรียมรูปภาพ...';

    let imageSource: image.ImageSource | undefined;
    let pixelMap: image.PixelMap | undefined;
    try {
      // เอาคำว่า this ออกจาก getContext() เพื่อลด Warning
      let context: common.UIAbilityContext = getContext() as common.UIAbilityContext;
      let resourceMgr = context.resourceManager;

      // ⚠️ อย่าลืมแก้ my_image ให้ตรงกับชื่อไฟล์ของคุณ
      let fileData: Uint8Array = await resourceMgr.getMediaContent($r('app.media.my_image'));
      let buffer: ArrayBufferLike = fileData.buffer;

      imageSource = image.createImageSource(buffer);
      pixelMap = await imageSource.createPixelMap();

      this.resultText = 'กำลังให้ AI อ่านข้อความ...';

      let visionInfo: textRecognition.VisionInfo = {
        pixelMap: pixelMap
      };

      let result = await textRecognition.recognizeText(visionInfo);

      if (result && result.value) {
        this.resultText = '✅ ข้อความที่พบในภาพ:\n\n' + result.value;
      } else {
        this.resultText = 'ไม่พบตัวหนังสือในภาพนี้ครับ';
      }

    } catch (error) { // ✅ แก้ตรงนี้: เอาคำว่า : unknown ออกแล้ว
      let errMsg: string = 'ไม่ทราบสาเหตุ';
      if (error instanceof Error) {
        errMsg = error.message;
      } else {
        errMsg = JSON.stringify(error);
      }
      this.resultText = '❌ เกิดข้อผิดพลาด:\n' + errMsg;
    } finally {
      try {
        await pixelMap?.release();
      } catch (error) {
        console.warn('Failed to release PixelMap');
      }
      try {
        await imageSource?.release();
      } catch (error) {
        console.warn('Failed to release ImageSource');
      }
    }
  }
}