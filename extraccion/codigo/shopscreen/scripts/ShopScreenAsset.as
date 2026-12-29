package
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import ui.UIWidget;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol224")]
   public dynamic class ShopScreenAsset extends MovieClip
   {
      
      public var sound_btn:SoundBtn;
      
      public var accept_btn:OKbtnShop;
      
      public var upBtn:MovieClip;
      
      public var shop:MovieClip;
      
      public var inventory:MovieClip;
      
      public var optionInfo:MovieClip;
      
      public var close_btn:CloseBtnShop;
      
      public var downBtn:MovieClip;
      
      public var blurContainer:MovieClip;
      
      public var player_gold_info:MovieClip;
      
      public function ShopScreenAsset()
      {
         super();
         addFrameScript(0,this.frame1,1,this.frame2,15,this.frame16,17,this.frame18,30,this.frame31);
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
      
      internal function frame31() : *
      {
         stop();
         dispatchEvent(new Event(UIWidget.FADE_OUT_OVER));
      }
   }
}

