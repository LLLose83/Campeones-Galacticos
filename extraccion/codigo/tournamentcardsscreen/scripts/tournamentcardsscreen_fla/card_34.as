package tournamentcardsscreen_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol51")]
   public dynamic class card_34 extends MovieClip
   {
      
      public var blockNumber:MovieClip;
      
      public var base:MovieClip;
      
      public var hitArea_mc:MovieClip;
      
      public function card_34()
      {
         super();
         addFrameScript(0,this.frame1,1,this.frame2,10,this.frame11,16,this.frame17);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame2() : *
      {
         stop();
      }
      
      internal function frame11() : *
      {
         stop();
      }
      
      internal function frame17() : *
      {
         stop();
         gotoAndStop("idle");
      }
   }
}

