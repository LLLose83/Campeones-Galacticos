package pyronite_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol113")]
   public dynamic class buzzshockOut_17 extends MovieClip
   {
      
      public var Omnitrix:OmnitrixLogo;
      
      public function buzzshockOut_17()
      {
         super();
         addFrameScript(20,this.frame21);
      }
      
      internal function frame21() : *
      {
         stop();
         parent.dispatchEvent(new Event("outEnd"));
      }
   }
}

