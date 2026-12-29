package battlehud_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1022")]
   public dynamic class scrollItemsButtonUp_106 extends MovieClip
   {
      
      public var base:MovieClip;
      
      public var hitArea_mc:MovieClip;
      
      public function scrollItemsButtonUp_106()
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

