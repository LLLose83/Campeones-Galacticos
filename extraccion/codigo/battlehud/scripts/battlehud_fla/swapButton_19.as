package battlehud_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol735")]
   public dynamic class swapButton_19 extends MovieClip
   {
      
      public var altered:MovieClip;
      
      public var container_mc:MovieClip;
      
      public var hitArea_mc:MovieClip;
      
      public function swapButton_19()
      {
         super();
         addFrameScript(0,this.frame1,1,this.frame2,2,this.frame3);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame2() : *
      {
         stop();
      }
      
      internal function frame3() : *
      {
         stop();
      }
   }
}

