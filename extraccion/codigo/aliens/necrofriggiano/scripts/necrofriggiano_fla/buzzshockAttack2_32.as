package necrofriggiano_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol160")]
   public dynamic class buzzshockAttack2_32 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockAttack2_32()
      {
         super();
         addFrameScript(37,this.frame38,77,this.frame78);
      }
      
      internal function frame38() : *
      {
         parent.dispatchEvent(new Event("attackImpact"));
      }
      
      internal function frame78() : *
      {
         stop();
         parent.dispatchEvent(new Event("attackEnd"));
      }
   }
}

