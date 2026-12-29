package transylian_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol336")]
   public dynamic class buzzshockAttack_83 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockAttack_83()
      {
         super();
         addFrameScript(21,this.frame22,44,this.frame45);
      }
      
      internal function frame22() : *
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

