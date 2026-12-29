package tutorial_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol93")]
   public dynamic class Congratulations_34 extends MovieClip
   {
      
      public var accept_btn:OKbtnReward;
      
      public function Congratulations_34()
      {
         super();
         addFrameScript(0,this.frame1,34,this.frame35,37,this.frame38,48,this.frame49,129,this.frame130);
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
         dispatchEvent(new Event("TutorialCongratulationsBenVoice"));
      }
      
      internal function frame49() : *
      {
         stop();
         dispatchEvent(new Event("fadeInOver"));
      }
      
      internal function frame130() : *
      {
         stop();
         dispatchEvent(new Event("fadeOutOver"));
      }
   }
}

