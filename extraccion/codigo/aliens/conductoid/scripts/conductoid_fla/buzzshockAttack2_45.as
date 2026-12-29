package conductoid_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol245")]
   public dynamic class buzzshockAttack2_45 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockAttack2_45()
      {
         super();
         addFrameScript(32,this.frame33,72,this.frame73);
      }
      
      internal function frame33() : *
      {
         parent.dispatchEvent(new Event("attackImpact"));
      }
      
      internal function frame73() : *
      {
         stop();
         parent.dispatchEvent(new Event("attackEnd"));
      }
   }
}

