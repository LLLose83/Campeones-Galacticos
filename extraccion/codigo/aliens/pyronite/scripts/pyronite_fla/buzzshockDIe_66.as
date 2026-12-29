package pyronite_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol250")]
   public dynamic class buzzshockDIe_66 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockDIe_66()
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

