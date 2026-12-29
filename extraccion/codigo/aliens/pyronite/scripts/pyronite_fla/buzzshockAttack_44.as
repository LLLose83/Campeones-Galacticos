package pyronite_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol233")]
   public dynamic class buzzshockAttack_44 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockAttack_44()
      {
         super();
         addFrameScript(19,this.frame20,44,this.frame45);
      }
      
      internal function frame20() : *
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

