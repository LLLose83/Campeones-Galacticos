package trainaliensscreen_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol997")]
   public dynamic class stat_agl_bar_296 extends MovieClip
   {
      
      public function stat_agl_bar_296()
      {
         super();
         addFrameScript(0,this.frame1);
      }
      
      public function get frame() : int
      {
         return currentFrame;
      }
      
      public function set frame(param1:int) : void
      {
         gotoAndStop(param1);
      }
      
      internal function frame1() : *
      {
         stop();
      }
   }
}

