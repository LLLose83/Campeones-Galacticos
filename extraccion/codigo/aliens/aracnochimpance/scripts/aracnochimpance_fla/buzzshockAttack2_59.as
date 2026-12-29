package aracnochimpance_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol245")]
   public dynamic class buzzshockAttack2_59 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockAttack2_59()
      {
         super();
         addFrameScript(37,this.frame38,55,this.frame56,61,this.frame62);
      }
      
      internal function frame38() : *
      {
         parent.dispatchEvent(new Event("attackImpact"));
      }
      
      internal function frame56() : *
      {
         parent.dispatchEvent(new Event("attackImpact"));
      }
      
      internal function frame62() : *
      {
         stop();
         parent.dispatchEvent(new Event("attackEnd"));
      }
   }
}

