package battlehud_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1065")]
   public dynamic class item_option_fx_123 extends MovieClip
   {
      
      public function item_option_fx_123()
      {
         super();
         addFrameScript(0,this.frame1,30,this.frame31);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame31() : *
      {
         stop();
         dispatchEvent(new Event("itemFxEnd"));
      }
   }
}

