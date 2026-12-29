package map_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol248")]
   public dynamic class medals_info_52 extends MovieClip
   {
      
      public var medals:MovieClip;
      
      public var hitArea_mc:MovieClip;
      
      public function medals_info_52()
      {
         super();
         addFrameScript(0,this.frame1,9,this.frame10,18,this.frame19);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame10() : *
      {
         stop();
      }
      
      internal function frame19() : *
      {
         stop();
         gotoAndStop("idle");
      }
   }
}

