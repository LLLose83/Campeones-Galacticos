package game_fla
{
   import flash.display.MovieClip;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol214")]
   public dynamic class Progress_62 extends MovieClip
   {
      
      public var progress_txt:TextField;
      
      public function Progress_62()
      {
         super();
         addFrameScript(99,this.frame100);
      }
      
      internal function frame100() : *
      {
         stop();
      }
   }
}

