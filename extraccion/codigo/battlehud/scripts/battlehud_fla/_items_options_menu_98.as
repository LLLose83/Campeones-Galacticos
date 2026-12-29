package battlehud_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1028")]
   public dynamic class _items_options_menu_98 extends MovieClip
   {
      
      public var upBtn:MovieClip;
      
      public var downBtn:MovieClip;
      
      public var option1:MovieClip;
      
      public var option2:MovieClip;
      
      public var option3:MovieClip;
      
      public var option4:MovieClip;
      
      public function _items_options_menu_98()
      {
         super();
         addFrameScript(0,this.frame1,22,this.frame23,28,this.frame29);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame23() : *
      {
         stop();
      }
      
      internal function frame29() : *
      {
         stop();
         dispatchEvent(new Event("menuOutOver"));
      }
   }
}

