package mapreward_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol157")]
   public dynamic class goldanimation_39 extends MovieClip
   {
      
      public function goldanimation_39()
      {
         super();
         addFrameScript(0,this.frame1,18,this.frame19,23,this.frame24);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame19() : *
      {
         parent.dispatchEvent(new Event("updateGold"));
      }
      
      internal function frame24() : *
      {
         stop();
      }
   }
}

