package
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import ui.UIWidget;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol114")]
   public dynamic class WatchSelectionAsset extends MovieClip
   {
      
      public var description:watchselectionScreenText;
      
      public var wrist:MovieClip;
      
      public var sound_btn:SoundBtn;
      
      public var accept_btn:LoadingContinueBtn;
      
      public var watchContainer:MovieClip;
      
      public var title:watchselectionScreenTitle;
      
      public var close_btn:CloseBtnPurchase;
      
      public var blurContainer:MovieClip;
      
      public function WatchSelectionAsset()
      {
         super();
         addFrameScript(0,this.frame1,1,this.frame2,37,this.frame38,39,this.frame40,49,this.frame50);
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
      
      internal function frame38() : *
      {
         dispatchEvent(new Event(UIWidget.FADE_IN_OVER));
         stop();
      }
      
      internal function frame40() : *
      {
         dispatchEvent(new Event(UIWidget.FADE_OUT));
      }
      
      internal function frame50() : *
      {
         stop();
         dispatchEvent(new Event(UIWidget.FADE_OUT_OVER));
      }
   }
}

