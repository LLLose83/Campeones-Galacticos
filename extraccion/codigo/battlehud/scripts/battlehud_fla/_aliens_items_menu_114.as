package battlehud_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1073")]
   public dynamic class _aliens_items_menu_114 extends MovieClip
   {
      
      public var title_mc:MovieClip;
      
      public var option1:MovieClip;
      
      public var item_info:MovieClip;
      
      public var option2:MovieClip;
      
      public var option3:MovieClip;
      
      public var option4:MovieClip;
      
      public function _aliens_items_menu_114()
      {
         super();
         addFrameScript(0,this.frame1,8,this.frame9,15,this.frame16);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame9() : *
      {
         stop();
      }
      
      internal function frame16() : *
      {
         stop();
         dispatchEvent(new Event("menuOutOver"));
      }
   }
}

