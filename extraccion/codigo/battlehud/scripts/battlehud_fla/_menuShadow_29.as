package battlehud_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol746")]
   public dynamic class _menuShadow_29 extends MovieClip
   {
      
      public function _menuShadow_29()
      {
         super();
         addFrameScript(0,this.frame1,22,this.frame23,31,this.frame32);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame23() : *
      {
         stop();
      }
      
      internal function frame32() : *
      {
         stop();
         gotoAndStop("idle");
         visible = false;
      }
   }
}

