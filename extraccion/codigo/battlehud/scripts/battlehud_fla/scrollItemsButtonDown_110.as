package battlehud_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1027")]
   public dynamic class scrollItemsButtonDown_110 extends MovieClip
   {
      
      public var base:MovieClip;
      
      public var hitArea_mc:MovieClip;
      
      public function scrollItemsButtonDown_110()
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

