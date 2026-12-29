package necrofriggiano_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol104")]
   public dynamic class buzzshockEnter_12 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockEnter_12()
      {
         super();
         addFrameScript(48,this.frame49);
      }
      
      internal function frame49() : *
      {
         stop();
         parent.dispatchEvent(new Event("enterEnd"));
      }
   }
}

