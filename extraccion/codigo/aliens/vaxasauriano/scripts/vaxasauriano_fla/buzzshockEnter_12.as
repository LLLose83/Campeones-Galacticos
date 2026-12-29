package vaxasauriano_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol152")]
   public dynamic class buzzshockEnter_12 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockEnter_12()
      {
         super();
         addFrameScript(47,this.frame48);
      }
      
      internal function frame48() : *
      {
         stop();
         parent.dispatchEvent(new Event("enterEnd"));
      }
   }
}

