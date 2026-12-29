package necrofriggiano_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol222")]
   public dynamic class buzzshockAttack_45 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockAttack_45()
      {
         super();
         addFrameScript(24,this.frame25,46,this.frame47);
      }
      
      internal function frame25() : *
      {
         parent.dispatchEvent(new Event("attackImpact"));
      }
      
      internal function frame47() : *
      {
         stop();
         parent.dispatchEvent(new Event("attackEnd"));
      }
   }
}

