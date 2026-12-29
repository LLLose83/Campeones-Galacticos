package mapreward_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol155")]
   public dynamic class xpanimation_37 extends MovieClip
   {
      
      public function xpanimation_37()
      {
         super();
         addFrameScript(0,this.frame1,17,this.frame18,22,this.frame23);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame18() : *
      {
         parent.dispatchEvent(new Event("updateXP"));
      }
      
      internal function frame23() : *
      {
         stop();
      }
   }
}

