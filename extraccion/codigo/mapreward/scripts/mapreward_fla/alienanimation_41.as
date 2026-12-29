package mapreward_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol161")]
   public dynamic class alienanimation_41 extends MovieClip
   {
      
      public function alienanimation_41()
      {
         super();
         addFrameScript(0,this.frame1,15,this.frame16,20,this.frame21);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame16() : *
      {
         parent.dispatchEvent(new Event("updateAlien"));
      }
      
      internal function frame21() : *
      {
         stop();
      }
   }
}

