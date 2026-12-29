package watchselectionscreen_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol44")]
   public dynamic class watch_37 extends MovieClip
   {
      
      public var watchBase:MovieClip;
      
      public var watchName:MovieClip;
      
      public var hitArea_mc:MovieClip;
      
      public function watch_37()
      {
         super();
         addFrameScript(0,this.frame1,1,this.frame2,10,this.frame11,16,this.frame17);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame2() : *
      {
         stop();
      }
      
      internal function frame11() : *
      {
         stop();
      }
      
      internal function frame17() : *
      {
         dispatchEvent(new Event("watchOutEnd"));
         stop();
      }
   }
}

