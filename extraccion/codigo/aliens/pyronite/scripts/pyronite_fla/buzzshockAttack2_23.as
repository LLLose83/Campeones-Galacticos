package pyronite_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol166")]
   public dynamic class buzzshockAttack2_23 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockAttack2_23()
      {
         super();
         addFrameScript(20,this.frame21,57,this.frame58);
      }
      
      internal function frame21() : *
      {
         parent.dispatchEvent(new Event("attackImpact"));
      }
      
      internal function frame58() : *
      {
         stop();
         parent.dispatchEvent(new Event("attackEnd"));
      }
   }
}

