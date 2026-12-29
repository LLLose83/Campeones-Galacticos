package teamselectionscreen_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1070")]
   public dynamic class cross_mc_309 extends MovieClip
   {
      
      public var hitArea_mc:MovieClip;
      
      public function cross_mc_309()
      {
         super();
         addFrameScript(0,this.frame1,8,this.frame9,13,this.frame14);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame9() : *
      {
         stop();
      }
      
      internal function frame14() : *
      {
         stop();
         gotoAndStop("idle");
      }
   }
}

