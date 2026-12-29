package aracnochimpance_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol366")]
   public dynamic class buzzshockDIe_120 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockDIe_120()
      {
         super();
         addFrameScript(56,this.frame57);
      }
      
      internal function frame57() : *
      {
         stop();
         parent.dispatchEvent(new Event("killEnd"));
      }
   }
}

