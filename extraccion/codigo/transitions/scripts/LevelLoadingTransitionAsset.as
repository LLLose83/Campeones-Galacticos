package
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import ui.UIWidget;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1074")]
   public dynamic class LevelLoadingTransitionAsset extends MovieClip
   {
      
      public var preloader_mc:MovieClip;
      
      public var sound_btn:SoundBtn;
      
      public var infoContainer_mc:MovieClip;
      
      public var back_btn:BackBtnLoading;
      
      public var continue_btn:LoadingContinueBtn;
      
      public function LevelLoadingTransitionAsset()
      {
         super();
         addFrameScript(0,this.frame1,1,this.frame2,27,this.frame28,29,this.frame30,47,this.frame48);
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
      
      internal function frame48() : *
      {
         stop();
         dispatchEvent(new Event(UIWidget.FADE_OUT_OVER));
      }
   }
}

