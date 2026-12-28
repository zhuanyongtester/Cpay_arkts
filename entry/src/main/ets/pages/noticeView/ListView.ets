import { CommonConstants } from "../../comm/CommonConstants";
import LazyDataSource from "../../dataModel/LazyDataSource";
import { NoticeModel, UserOperationModel } from "../../dataModel/NoticeModel";
import { promptAction, router } from '@kit.ArkUI'
import AuthRequest from '../../auth/AuthRequst';
import comm from "../../comm/Common";
import { emitter } from "@kit.BasicServicesKit";
import {NotificationModel} from '../../dataModel/NotificationModel';
import Notification from '../../hmkit/Notification';
import { ListExchange, ListExchangeCtrl } from '@ohos-cases/listexchange';
import { Logger } from "../../utils/Logger";


@Component
export struct ListView {
  private logger=new Logger("ListView");
  private  listData: LazyDataSource<NoticeModel> = new LazyDataSource(); // 外部传入数据源
  @Prop userId: string;
  @Prop accessToken: string;
  @State dummyState: number = 0;
  @State listOpacity: number = 1.0;
  @State noticeList: LazyDataSource<NoticeModel> = new LazyDataSource();
  @State listExchangeCtrl: ListExchangeCtrl<NoticeModel> = new ListExchangeCtrl();
  @State isClicking: boolean = false;
  private action_read: string = "read";
  private action_collect: string = "collect";
  private action_unCollect: string = "unCollect";
  @State collectionStatus:boolean=false;
  private startAnimation() {
    animateTo({ duration: 300 }, () => {
      this.listOpacity = 1.0;
    });
  }

  aboutToAppear(): void {
    this.listExchangeCtrl.initData(this.listData.getDataList());
    this.logger.debug(JSON.stringify(this.listData.getDataList()));

  }

  getNotice() {
   let noticeList=this.listData.getDataList();
   let isReadNumber=0;

    for(const notice of noticeList){
       if(!notice.isRead){
         isReadNumber++;
       }

    }
    if(noticeList.length!=0){
      let noticeFirst=noticeList[0];
      if(!noticeFirst.isRead){
        let noticeTitle=new NotificationModel(noticeFirst.id,noticeFirst.title,noticeFirst.content,isReadNumber)
        noticeTitle.additionalText=String(noticeFirst.title);

      }
    }

  }


  @Builder
  deductionView(item: NoticeModel) {
    Row() {
      Image(item.uri)
        .width($r('app.float.ske_image_width'))
        .height($r('app.float.ske_image_height'))
        .borderRadius(8)
        .margin({ left: 4 })

      Column({ space: 4 }) {
        Text(item.title)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .maxLines(1)

        Text(item.content)
          .fontSize(14)
          .maxLines(2)
          .opacity(0.6)
      }
      .layoutWeight(1)
      .margin({ left: 12 })
      .alignItems(HorizontalAlign.Start)
      .onClick(async () => {
        await this.getReadRouter(item.id, this.action_read, item)
      })

      Column() {
        Row() {
          Text(item.time)
            .fontSize(12)
            .fontColor('#888888')
          Blank()
        }
        .margin({ left: 12, right: 12, top: 4 })

        Row() {
          Text(this.getReadStatus(item.isRead))
            .fontSize(10)
            .fontColor("#BBBBBB")
            .fontWeight(FontWeight.Medium)
          Blank()
        }
        .margin({ left: 12, right: 12, top: 2 })

        Row() {
          Text(this.getCollectionIcon(item.isCollection))
            .fontSize(18)
          Blank()
        }
        .margin({
          left: 12,
          right: 12,
          top: 2,
          bottom: 8
        })
        .onClick(async () => {
          if (item.isCollection) {
            await this.getOperationCollect(item, this.action_unCollect);
          } else {
            await this.getOperationCollect(item, this.action_collect);
          }
        })
      }
      .alignItems(HorizontalAlign.End)
    }
    .padding($r("app.float.ske_md_padding_margin"))
    .backgroundColor(Color.White)
    .borderRadius(12)
  }
  @Builder
  ListUpdate(getList: LazyDataSource<NoticeModel>) {
    Row() {
      List({ space: CommonConstants.SPACE_12 }) {
        LazyForEach(getList, (item: NoticeModel) => {
          ListItem() {
            Row() {
              Image(item.uri)
                .width($r('app.float.ske_image_width'))
                .height($r('app.float.ske_image_height'))
                .borderRadius(8)
                .margin({ left: 4 })

              Column({ space: 4 }) {
                Text(item.title)
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .maxLines(1)

                Text(item.content)
                  .fontSize(14)
                  .maxLines(2)
                  .opacity(0.6)
              }
              .layoutWeight(1)
              .margin({ left: 12 })
              .alignItems(HorizontalAlign.Start)
              .onClick(async () => {
                await this.getReadRouter(item.id, this.action_read, item)
              })

              Column() {
                Row() {
                  Text(item.time)
                    .fontSize(12)
                    .fontColor('#888888')
                  Blank()
                }
                .margin({ left: 12, right: 12, top: 4 })

                Row() {
                  Text(this.getReadStatus(item.isRead))
                    .fontSize(10)
                    .fontColor("#BBBBBB")
                    .fontWeight(FontWeight.Medium)
                  Blank()
                }
                .margin({ left: 12, right: 12, top: 2 })

                Row() {
                  Text(this.getCollectionIcon(item.isCollection))
                    .fontSize(18)
                  Blank()
                }
                .margin({
                  left: 12,
                  right: 12,
                  top: 2,
                  bottom: 8
                })
                .onClick(async () => {
                  if (item.isCollection) {
                    await this.getOperationCollect(item, this.action_unCollect);
                  } else {
                    await this.getOperationCollect(item, this.action_collect);
                  }
                })
              }
              .alignItems(HorizontalAlign.End)
            }
            .padding($r("app.float.ske_md_padding_margin"))
            .backgroundColor(Color.White)
            .borderRadius(12)
          }
        }, (item: NoticeModel): string => item.id.toString())
      }
      .layoutWeight(CommonConstants.LAYOUT_WEIGHT)
      .scrollBar(BarState.Off)
      .padding({
        left: $r("app.float.ske_md_padding_margin"),
        right: $r("app.float.ske_md_padding_margin")
      })
    }
    .alignItems(VerticalAlign.Top)
    .height(CommonConstants.FULL_PERCENT)
    .width(CommonConstants.FULL_PERCENT)
    .opacity(this.listOpacity)
    .onAppear(() => {
      this.startAnimation();
    })
  }

  build() {
    Row() {

      this.ListUpdate(this.listData);
    }
  }

  getReadStatus(status: boolean): string {
    return status ? "已读" : "未读";
  }

  getCollectionStatus(status: boolean): string {
    return status ? "已收藏" : "取消收藏";
  }

  getCollectionIcon(isCollected: boolean): string {
    return isCollected ? '★' : '☆';
  }

  async getOperationCollect(item: NoticeModel, action: string) {
    const result =
      await AuthRequest.userDoOperation(new UserOperationModel(item.id, action, this.userId, this.accessToken));
    if (result) {
      this.collectionStatus=result.isCollected;
      const message = this.getCollectionStatus(result.isCollected);
      promptAction.showToast({ message });
      item.isCollection = result.isCollected
      this.updateItem(item.id);      // 更新数据
      // this.dummyState++;        // 强制刷新页面
    } else {
      promptAction.showToast({ message: "收藏失败" });
    }
  }

  updateItem(id: number) {
    const formattedList: NoticeModel[] = [];
    for (const item of this.noticeList.getDataList()) {
      if (item.id === id) {
        item.isCollection = !item.isCollection;
      }
      formattedList.push(item);
    }

    const updatedData = new LazyDataSource<NoticeModel>();
    formattedList.forEach(item => updatedData.pushData(item));
    this.noticeList = updatedData;

  }

  cloneList(source: LazyDataSource<NoticeModel>): LazyDataSource<NoticeModel> {
    const newList = new LazyDataSource<NoticeModel>();
    source.getDataList().forEach(item => {
      const clone = new NoticeModel(
        item.id,
        item.uri,
        item.title,
        item.content,
        item.collections,
        item.isCollection,
        item.type,
        item.time, // 如果有其他字段，也要逐一拷贝
        item.isRead
      );
      newList.pushData(clone);
    });
    return newList;
  }

  async getReadRouter(id: number, action: string, notice: NoticeModel) {
    const result = await AuthRequest.userDoOperation(new UserOperationModel(id, action, this.userId, this.accessToken));
    if (result) {
      promptAction.showToast({ message: this.getReadStatus(result.isRead) })
      router.pushUrl({
        url: comm.NoticeDetail,
        params: notice
      })
    } else {
      promptAction.showToast({ message: "跳转失败" })
    }

  }

  onPageShow(): void {

    // this.noticeList = this.cloneList(this.listData);
    this.startAnimation();
  }
}
