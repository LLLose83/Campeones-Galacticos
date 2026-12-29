package map_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol155")]
   public dynamic class RELOJ_42 extends MovieClip
   {
      
      public var watch:MovieClip;
      
      public function RELOJ_42()
      {
         super();
         addFrameScript(56,this.frame57,69,this.frame70);
      }
      
      internal function frame57() : *
      {
         dispatchEvent(new Event("OmnitrixTurnOn"));
      }
      
      internal function frame70() : *
      {
         stop();
      }
   }
}

