package
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import ui.UIWidget;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol169")]
   public dynamic class MapRewardAsset extends MovieClip
   {
      
      public var accept_btn:OKbtnReward;
      
      public var rewardsContainer:MovieClip;
      
      public var fxContainer:MovieClip;
      
      public var title:maprewardScreenTitle;
      
      public var close_btn:CloseBtnReward;
      
      public var blurContainer:MovieClip;
      
      public function MapRewardAsset()
      {
         super();
         addFrameScript(0,this.frame1,1,this.frame2,15,this.frame16,17,this.frame18,39,this.frame40);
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
      
      internal function frame40() : *
      {
         stop();
         dispatchEvent(new Event(UIWidget.FADE_OUT_OVER));
      }
   }
}

