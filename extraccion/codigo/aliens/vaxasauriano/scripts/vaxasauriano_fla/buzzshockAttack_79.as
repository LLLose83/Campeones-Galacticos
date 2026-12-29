package vaxasauriano_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol279")]
   public dynamic class buzzshockAttack_79 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockAttack_79()
      {
         super();
         addFrameScript(19,this.frame20,47,this.frame48);
      }
      
      internal function frame20() : *
      {
         parent.dispatchEvent(new Event("attackImpact"));
      }
      
      internal function frame48() : *
      {
         stop();
         parent.dispatchEvent(new Event("attackEnd"));
      }
   }
}

