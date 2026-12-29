package
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import ui.UIWidget;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1093")]
   public dynamic class TrainAliensScreenAsset extends MovieClip
   {
      
      public var alienName:MovieClip;
      
      public var train_def_btn:PlayBtnTeam;
      
      public var train_agl_btn:PlayBtnTeam;
      
      public var sound_btn:SoundBtn;
      
      public var gold:MovieClip;
      
      public var alienSelectedInfo:MovieClip;
      
      public var title:TeamScreenTitle;
      
      public var train_str_btn:PlayBtnTeam;
      
      public var play_btn:PlayBtnTraining;
      
      public var close_btn:CloseBtnTeam;
      
      public var blurContainer:MovieClip;
      
      public var clickBlocker:MovieClip;
      
      public var alienOptionsMc:MovieClip;
      
      public function TrainAliensScreenAsset()
      {
         super();
         addFrameScript(0,this.frame1,1,this.frame2,29,this.frame30,30,this.frame31,46,this.frame47);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame2() : *
      {
         dispatchEvent(new Event(UIWidget.FADE_IN));
         play();
      }
      
      internal function frame30() : *
      {
         dispatchEvent(new Event(UIWidget.FADE_IN_OVER));
         stop();
      }
      
      internal function frame31() : *
      {
         dispatchEvent(new Event(UIWidget.FADE_OUT));
      }
      
      internal function frame47() : *
      {
         stop();
         dispatchEvent(new Event(UIWidget.FADE_OUT_OVER));
      }
   }
}

