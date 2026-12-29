package battlehud_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol833")]
   public dynamic class _defense_options_menu_39 extends MovieClip
   {
      
      public var option1:MovieClip;
      
      public var option2:MovieClip;
      
      public var option3:MovieClip;
      
      public var option4:MovieClip;
      
      public function _defense_options_menu_39()
      {
         super();
         addFrameScript(0,this.frame1,22,this.frame23,31,this.frame32);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame23() : *
      {
         stop();
      }
      
      internal function frame32() : *
      {
         stop();
         dispatchEvent(new Event("menuOutOver"));
      }
   }
}

