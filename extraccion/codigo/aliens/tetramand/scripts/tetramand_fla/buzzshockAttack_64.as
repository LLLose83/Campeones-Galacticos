package tetramand_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol179")]
   public dynamic class buzzshockAttack_64 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockAttack_64()
      {
         super();
         addFrameScript(17,this.frame18,39,this.frame40);
      }
      
      internal function frame18() : *
      {
         parent.dispatchEvent(new Event("attackImpact"));
      }
      
      internal function frame40() : *
      {
         stop();
         parent.dispatchEvent(new Event("attackEnd"));
      }
   }
}

