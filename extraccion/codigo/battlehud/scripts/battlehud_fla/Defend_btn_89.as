package battlehud_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol941")]
   public dynamic class Defend_btn_89 extends MovieClip
   {
      
      public var textContainer:DefenseBtnText;
      
      public var hitArea_mc:MovieClip;
      
      public function Defend_btn_89()
      {
         super();
         addFrameScript(0,this.frame1,1,this.frame2,2,this.frame3,3,this.frame4,13,this.frame14,20,this.frame21);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame2() : *
      {
         stop();
      }
      
      internal function frame3() : *
      {
         stop();
      }
      
      internal function frame4() : *
      {
         stop();
      }
      
      internal function frame14() : *
      {
         stop();
         dispatchEvent(new Event("overEnd"));
      }
      
      internal function frame21() : *
      {
         stop();
         dispatchEvent(new Event("outEnd"));
      }
   }
}

