package map_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol150")]
   public dynamic class watch_44 extends MovieClip
   {
      
      public var base:MovieClip;
      
      public var hitArea_mc:MovieClip;
      
      public function watch_44()
      {
         super();
         addFrameScript(0,this.frame1,7,this.frame8,14,this.frame15);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame8() : *
      {
         stop();
      }
      
      internal function frame15() : *
      {
         stop();
         gotoAndStop("idle");
      }
   }
}

