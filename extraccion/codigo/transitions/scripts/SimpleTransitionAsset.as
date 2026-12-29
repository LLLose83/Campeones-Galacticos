package
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import ui.UIWidget;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1075")]
   public dynamic class SimpleTransitionAsset extends MovieClip
   {
      
      public function SimpleTransitionAsset()
      {
         super();
         addFrameScript(0,this.frame1,1,this.frame2,14,this.frame15,16,this.frame17,44,this.frame45);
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
      
      internal function frame15() : *
      {
         dispatchEvent(new Event(UIWidget.FADE_IN_OVER));
      }
      
      internal function frame17() : *
      {
         dispatchEvent(new Event(UIWidget.FADE_OUT));
      }
      
      internal function frame45() : *
      {
         stop();
         dispatchEvent(new Event(UIWidget.FADE_OUT_OVER));
      }
   }
}

