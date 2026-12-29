package vaxasauriano_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol311")]
   public dynamic class buzzshockMIss_108 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockMIss_108()
      {
         super();
         addFrameScript(46,this.frame47);
      }
      
      internal function frame47() : *
      {
         stop();
         parent.dispatchEvent(new Event("missEnd"));
      }
   }
}

