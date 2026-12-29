package battlehud_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol670")]
   public dynamic class effecthudsymbol_7 extends MovieClip
   {
      
      public var effectContainer:MovieClip;
      
      public var hitArea_mc:MovieClip;
      
      public function effecthudsymbol_7()
      {
         super();
         addFrameScript(0,this.frame1,12,this.frame13,34,this.frame35,42,this.frame43);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame13() : *
      {
         dispatchEvent(new Event("enterEnd"));
         gotoAndStop("idle");
      }
      
      internal function frame35() : *
      {
         stop();
         dispatchEvent(new Event("hitEnd"));
      }
      
      internal function frame43() : *
      {
         stop();
         dispatchEvent(new Event("exitEnd"));
      }
   }
}

