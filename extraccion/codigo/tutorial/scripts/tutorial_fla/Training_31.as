package tutorial_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol76")]
   public dynamic class Training_31 extends MovieClip
   {
      
      public function Training_31()
      {
         super();
         addFrameScript(0,this.frame1,5,this.frame6,7,this.frame8,9,this.frame10,16,this.frame17);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame6() : *
      {
         dispatchEvent(new Event("ArrowIn"));
      }
      
      internal function frame8() : *
      {
         dispatchEvent(new Event("ArrowIn"));
      }
      
      internal function frame10() : *
      {
         dispatchEvent(new Event("ArrowIn"));
      }
      
      internal function frame17() : *
      {
         stop();
      }
   }
}

