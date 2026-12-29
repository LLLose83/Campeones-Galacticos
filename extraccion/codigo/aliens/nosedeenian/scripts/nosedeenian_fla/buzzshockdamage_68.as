package nosedeenian_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol219")]
   public dynamic class buzzshockdamage_68 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockdamage_68()
      {
         super();
         addFrameScript(17,this.frame18);
      }
      
      internal function frame18() : *
      {
         stop();
         parent.dispatchEvent(new Event("hitEnd"));
      }
   }
}

