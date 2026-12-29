package teamselectionscreen_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol65")]
   public dynamic class alienOption_270 extends MovieClip
   {
      
      public var selector:MovieClip;
      
      public var picture:MovieClip;
      
      public var hitArea_mc:MovieClip;
      
      public function alienOption_270()
      {
         super();
         addFrameScript(0,this.frame1,1,this.frame2,8,this.frame9,15,this.frame16);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame2() : *
      {
         stop();
      }
      
      internal function frame9() : *
      {
         stop();
      }
      
      internal function frame16() : *
      {
         stop();
         dispatchEvent(new Event("optionOutEnd"));
      }
   }
}

