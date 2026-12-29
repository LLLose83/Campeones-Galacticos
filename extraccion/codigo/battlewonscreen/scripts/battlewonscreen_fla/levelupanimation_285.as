package battlewonscreen_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol975")]
   public dynamic class levelupanimation_285 extends MovieClip
   {
      
      public function levelupanimation_285()
      {
         super();
         addFrameScript(0,this.frame1,35,this.frame36);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame36() : *
      {
         stop();
         gotoAndStop("idle");
      }
   }
}

