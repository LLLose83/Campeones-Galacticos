package tutorial_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol70")]
   public dynamic class FightIntro_25 extends MovieClip
   {
      
      public var accept_btn:OKbtnReward;
      
      public function FightIntro_25()
      {
         super();
         addFrameScript(0,this.frame1,34,this.frame35,37,this.frame38,48,this.frame49,125,this.frame126,126,this.frame127,137,this.frame138);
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
         dispatchEvent(new Event("TutorialQuickFightIntroBenVoice"));
      }
      
      internal function frame49() : *
      {
         stop();
         dispatchEvent(new Event("fadeInOver"));
      }
      
      internal function frame126() : *
      {
         dispatchEvent(new Event("BenOut"));
      }
      
      internal function frame127() : *
      {
         dispatchEvent(new Event("ArrowIn"));
      }
      
      internal function frame138() : *
      {
         stop();
      }
   }
}

