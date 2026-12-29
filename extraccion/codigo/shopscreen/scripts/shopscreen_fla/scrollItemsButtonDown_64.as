package shopscreen_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol137")]
   public dynamic class scrollItemsButtonDown_64 extends MovieClip
   {
      
      public var base:MovieClip;
      
      public var hitArea_mc:MovieClip;
      
      public function scrollItemsButtonDown_64()
      {
         super();
         addFrameScript(0,this.frame1,8,this.frame9,14,this.frame15);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame9() : *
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

