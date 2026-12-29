package conductoid_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol290")]
   public dynamic class buzzshockDIe_96 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockDIe_96()
      {
         super();
         addFrameScript(50,this.frame51);
      }
      
      internal function frame51() : *
      {
         stop();
         parent.dispatchEvent(new Event("killEnd"));
      }
   }
}

