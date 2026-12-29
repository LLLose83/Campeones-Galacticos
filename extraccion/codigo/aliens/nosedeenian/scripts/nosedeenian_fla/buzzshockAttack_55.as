package nosedeenian_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol182")]
   public dynamic class buzzshockAttack_55 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockAttack_55()
      {
         super();
         addFrameScript(12,this.frame13,26,this.frame27);
      }
      
      internal function frame13() : *
      {
         parent.dispatchEvent(new Event("attackImpact"));
      }
      
      internal function frame27() : *
      {
         stop();
         parent.dispatchEvent(new Event("attackEnd"));
      }
   }
}

