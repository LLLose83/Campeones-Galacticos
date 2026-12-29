package insectoid_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol100")]
   public dynamic class buzzshockOut_30 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockOut_30()
      {
         super();
         addFrameScript(16,this.frame17);
      }
      
      internal function frame17() : *
      {
         stop();
         parent.dispatchEvent(new Event("outEnd"));
      }
   }
}

