package tetramand_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol204")]
   public dynamic class buzzshockMIss_71 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockMIss_71()
      {
         super();
         addFrameScript(35,this.frame36);
      }
      
      internal function frame36() : *
      {
         stop();
         parent.dispatchEvent(new Event("missEnd"));
      }
   }
}

