package tutorial_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol59")]
   public dynamic class AlienSelectionIntro_23 extends MovieClip
   {
      
      public var accept_btn:OKbtnReward;
      
      public function AlienSelectionIntro_23()
      {
         super();
         addFrameScript(0,this.frame1,34,this.frame35,37,this.frame38,48,this.frame49,120,this.frame121,128,this.frame129);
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
         dispatchEvent(new Event("TutorialAlienSelectionIntroBenVoice"));
      }
      
      internal function frame49() : *
      {
         stop();
         dispatchEvent(new Event("fadeInOver"));
      }
      
      internal function frame121() : *
      {
         dispatchEvent(new Event("BenOut"));
      }
      
      internal function frame129() : *
      {
         stop();
         dispatchEvent(new Event("fadeOutOver"));
      }
   }
}

