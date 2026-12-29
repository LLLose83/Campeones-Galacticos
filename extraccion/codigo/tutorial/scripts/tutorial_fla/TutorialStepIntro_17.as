package tutorial_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol38")]
   public dynamic class TutorialStepIntro_17 extends MovieClip
   {
      
      public var accept_btn:OKbtnReward;
      
      public function TutorialStepIntro_17()
      {
         super();
         addFrameScript(0,this.frame1,1,this.frame2,4,this.frame5,17,this.frame18,104,this.frame105);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame2() : *
      {
         dispatchEvent(new Event("BenIn"));
      }
      
      internal function frame5() : *
      {
         dispatchEvent(new Event("TutorialIntroBenVoice"));
      }
      
      internal function frame18() : *
      {
         stop();
         dispatchEvent(new Event("fadeInOver"));
      }
      
      internal function frame105() : *
      {
         stop();
         dispatchEvent(new Event("fadeOutOver"));
      }
   }
}

