package pyronite_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol253")]
   public dynamic class buzzshockMIss_68 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockMIss_68()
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

