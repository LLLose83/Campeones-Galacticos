package
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import ui.UIWidget;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol333")]
   public dynamic class FirstAlienScreenAsset extends MovieClip
   {
      
      public var alienName:titleText;
      
      public var alien1:MovieClip;
      
      public var alien2:MovieClip;
      
      public var alien3:MovieClip;
      
      public var sound_btn:SoundBtn;
      
      public var title:descriptionText;
      
      public var blurContainer:MovieClip;
      
      public var clickBlocker:MovieClip;
      
      public function FirstAlienScreenAsset()
      {
         super();
         addFrameScript(0,this.frame1,1,this.frame2,39,this.frame40,40,this.frame41,47,this.frame48);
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
      
      internal function frame40() : *
      {
         dispatchEvent(new Event(UIWidget.FADE_IN_OVER));
         stop();
      }
      
      internal function frame41() : *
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

