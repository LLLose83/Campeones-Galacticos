package tutorial_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol41")]
   public dynamic class WatchIntro_21 extends MovieClip
   {
      
      public var accept_btn:OKbtnReward;
      
      public function WatchIntro_21()
      {
         super();
         addFrameScript(0,this.frame1,1,this.frame2,85,this.frame86,92,this.frame93);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame2() : *
      {
         dispatchEvent(new Event("ChangeText"));
         stop();
         dispatchEvent(new Event("fadeInOver"));
      }
      
      internal function frame86() : *
      {
         dispatchEvent(new Event("BenOut"));
      }
      
      internal function frame93() : *
      {
         stop();
         dispatchEvent(new Event("fadeOutOver"));
      }
   }
}

