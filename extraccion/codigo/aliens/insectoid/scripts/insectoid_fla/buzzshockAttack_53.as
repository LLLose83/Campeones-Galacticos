package insectoid_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol153")]
   public dynamic class buzzshockAttack_53 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockAttack_53()
      {
         super();
         addFrameScript(21,this.frame22,36,this.frame37);
      }
      
      internal function frame22() : *
      {
         parent.dispatchEvent(new Event("attackImpact"));
      }
      
      internal function frame37() : *
      {
         stop();
         parent.dispatchEvent(new Event("attackEnd"));
      }
   }
}

