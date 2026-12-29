package mapreward_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol159")]
   public dynamic class medalanimation_40 extends MovieClip
   {
      
      public function medalanimation_40()
      {
         super();
         addFrameScript(0,this.frame1,16,this.frame17,21,this.frame22);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame17() : *
      {
         parent.dispatchEvent(new Event("updateMedals"));
      }
      
      internal function frame22() : *
      {
         stop();
      }
   }
}

