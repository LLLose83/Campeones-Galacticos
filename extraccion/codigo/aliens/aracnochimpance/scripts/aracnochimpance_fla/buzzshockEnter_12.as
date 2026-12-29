package aracnochimpance_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol163")]
   public dynamic class buzzshockEnter_12 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockEnter_12()
      {
         super();
         addFrameScript(44,this.frame45);
      }
      
      internal function frame45() : *
      {
         stop();
         parent.dispatchEvent(new Event("enterEnd"));
      }
   }
}

