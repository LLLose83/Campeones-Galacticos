package nosedeenian_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol202")]
   public dynamic class buzzshockHitted_58 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockHitted_58()
      {
         super();
         addFrameScript(19,this.frame20);
      }
      
      internal function frame20() : *
      {
         stop();
         parent.dispatchEvent(new Event("hitEnd"));
      }
   }
}

