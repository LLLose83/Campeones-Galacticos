package splixson_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol202")]
   public dynamic class buzzshockAttack_64 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockAttack_64()
      {
         super();
         addFrameScript(23,this.frame24,42,this.frame43);
      }
      
      internal function frame24() : *
      {
         parent.dispatchEvent(new Event("attackImpact"));
      }
      
      internal function frame43() : *
      {
         stop();
         parent.dispatchEvent(new Event("attackEnd"));
      }
   }
}

