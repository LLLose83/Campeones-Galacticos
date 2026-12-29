package
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import ui.UIWidget;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol39")]
   public dynamic class NoGoldAsset extends MovieClip
   {
      
      public var description:goldScreenText;
      
      public var accept_btn:OKbtnPurchase;
      
      public var title:goldScreenTitle;
      
      public var close_btn:CloseBtnReward;
      
      public var blurContainer:MovieClip;
      
      public function NoGoldAsset()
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

