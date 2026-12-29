package vaxasauriano_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol244")]
   public dynamic class buzzshockAttack2_56 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockAttack2_56()
      {
         super();
         addFrameScript(25,this.frame26,69,this.frame70);
      }
      
      internal function frame26() : *
      {
         parent.dispatchEvent(new Event("attackImpact"));
      }
      
      internal function frame70() : *
      {
         stop();
         parent.dispatchEvent(new Event("attackEnd"));
      }
   }
}

