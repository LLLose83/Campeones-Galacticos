package transylian_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol310")]
   public dynamic class buzzshockAttack2_67 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockAttack2_67()
      {
         super();
         addFrameScript(36,this.frame37,85,this.frame86);
      }
      
      internal function frame37() : *
      {
         parent.dispatchEvent(new Event("attackImpact"));
      }
      
      internal function frame86() : *
      {
         stop();
         parent.dispatchEvent(new Event("attackEnd"));
      }
   }
}

