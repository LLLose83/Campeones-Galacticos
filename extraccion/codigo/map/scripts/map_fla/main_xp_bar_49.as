package map_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol228")]
   public dynamic class main_xp_bar_49 extends MovieClip
   {
      
      public function main_xp_bar_49()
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

