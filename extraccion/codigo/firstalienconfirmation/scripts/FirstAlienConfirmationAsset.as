package
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import ui.UIWidget;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol326")]
   public dynamic class FirstAlienConfirmationAsset extends MovieClip
   {
      
      public var alienName:titletext;
      
      public var alien:MovieClip;
      
      public var sound_btn:SoundBtn;
      
      public var blurContainer:MovieClip;
      
      public var clickBlocker:MovieClip;
      
      public function FirstAlienConfirmationAsset()
      {
         super();
         addFrameScript(0,this.frame1,1,this.frame2,26,this.frame27,27,this.frame28,33,this.frame34);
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
      
      internal function frame27() : *
      {
         dispatchEvent(new Event(UIWidget.FADE_IN_OVER));
         stop();
      }
      
      internal function frame28() : *
      {
         dispatchEvent(new Event(UIWidget.FADE_OUT));
      }
      
      internal function frame34() : *
      {
         stop();
         dispatchEvent(new Event(UIWidget.FADE_OUT_OVER));
      }
   }
}

