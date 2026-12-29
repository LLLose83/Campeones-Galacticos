package tutorial_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol96")]
   public dynamic class Congratulations2_36 extends MovieClip
   {
      
      public var accept_btn:OKbtnReward;
      
      public function Congratulations2_36()
      {
         super();
         addFrameScript(0,this.frame1,1,this.frame2,81,this.frame82,91,this.frame92);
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
      
      internal function frame82() : *
      {
         dispatchEvent(new Event("BenOut"));
      }
      
      internal function frame92() : *
      {
         stop();
         dispatchEvent(new Event("fadeOutOver"));
      }
   }
}

