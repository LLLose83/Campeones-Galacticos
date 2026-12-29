package tetramand_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol202")]
   public dynamic class buzzshockDIe_69 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockDIe_69()
      {
         super();
         addFrameScript(54,this.frame55);
      }
      
      internal function frame55() : *
      {
         stop();
         parent.dispatchEvent(new Event("killEnd"));
      }
   }
}

