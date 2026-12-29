package vaxasauriano_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol306")]
   public dynamic class buzzshockHitted_99 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockHitted_99()
      {
         super();
         addFrameScript(19,this.frame20);
      }
      
      internal function frame20() : *
      {
         stop();
         parent.dispatchEvent(new Event("hitEnd"));
      }
   }
}

