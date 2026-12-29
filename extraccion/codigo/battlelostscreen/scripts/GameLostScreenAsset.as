package
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import ui.UIWidget;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol54")]
   public dynamic class GameLostScreenAsset extends MovieClip
   {
      
      public var q_map_btn:OKbtnMap;
      
      public var description:MovieClip;
      
      public var t_map_btn:OKbtnMap;
      
      public var q_retry_btn:RetrybtnGameLost;
      
      public var title:lostScreenTitle;
      
      public var blurContainer:MovieClip;
      
      public function GameLostScreenAsset()
      {
         super();
         addFrameScript(0,this.frame1,1,this.frame2,15,this.frame16,17,this.frame18,22,this.frame23);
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
      
      internal function frame16() : *
      {
         dispatchEvent(new Event(UIWidget.FADE_IN_OVER));
         stop();
      }
      
      internal function frame18() : *
      {
         dispatchEvent(new Event(UIWidget.FADE_OUT));
      }
      
      internal function frame23() : *
      {
         stop();
         dispatchEvent(new Event(UIWidget.FADE_OUT_OVER));
      }
   }
}

