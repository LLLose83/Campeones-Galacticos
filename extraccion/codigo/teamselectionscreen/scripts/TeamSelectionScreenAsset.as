package
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import ui.UIWidget;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1120")]
   public dynamic class TeamSelectionScreenAsset extends MovieClip
   {
      
      public var sound_btn:SoundBtn;
      
      public var alienSelectedInfo:MovieClip;
      
      public var aliensSelectedMc:MovieClip;
      
      public var title:TeamScreenTitle;
      
      public var close_btn:CloseBtnPurchase;
      
      public var play_btn:PlayBtnTeam;
      
      public var blurContainer:MovieClip;
      
      public var clickBlocker:MovieClip;
      
      public var alienOptionsMc:MovieClip;
      
      public function TeamSelectionScreenAsset()
      {
         super();
         addFrameScript(0,this.frame1,1,this.frame2,27,this.frame28,29,this.frame30,46,this.frame47);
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
      
      internal function frame28() : *
      {
         dispatchEvent(new Event(UIWidget.FADE_IN_OVER));
         stop();
      }
      
      internal function frame30() : *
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

