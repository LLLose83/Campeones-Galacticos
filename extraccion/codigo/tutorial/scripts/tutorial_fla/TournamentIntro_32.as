package tutorial_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol81")]
   public dynamic class TournamentIntro_32 extends MovieClip
   {
      
      public var accept_btn:OKbtnReward;
      
      public function TournamentIntro_32()
      {
         super();
         addFrameScript(0,this.frame1,34,this.frame35,37,this.frame38,48,this.frame49,110,this.frame111,111,this.frame112,122,this.frame123);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame35() : *
      {
         dispatchEvent(new Event("BenIn"));
      }
      
      internal function frame38() : *
      {
         dispatchEvent(new Event("TutorialTournamentIntroBenVoice"));
      }
      
      internal function frame49() : *
      {
         stop();
         dispatchEvent(new Event("fadeInOver"));
      }
      
      internal function frame111() : *
      {
         dispatchEvent(new Event("BenOut"));
      }
      
      internal function frame112() : *
      {
         dispatchEvent(new Event("ArrowIn"));
      }
      
      internal function frame123() : *
      {
         stop();
      }
   }
}

