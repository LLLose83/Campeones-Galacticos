package aracnochimpance_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol308")]
   public dynamic class buzzshockAttack_100 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockAttack_100()
      {
         super();
         addFrameScript(15,this.frame16,36,this.frame37,44,this.frame45);
      }
      
      internal function frame16() : *
      {
         parent.dispatchEvent(new Event("attackImpact"));
      }
      
      internal function frame37() : *
      {
         parent.dispatchEvent(new Event("attackImpact"));
      }
      
      internal function frame45() : *
      {
         stop();
         parent.dispatchEvent(new Event("attackEnd"));
      }
   }
}

