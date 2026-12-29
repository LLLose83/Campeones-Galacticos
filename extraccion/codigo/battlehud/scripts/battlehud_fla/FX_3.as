package battlehud_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol646")]
   public dynamic class FX_3 extends MovieClip
   {
      
      public function FX_3()
      {
         super();
         addFrameScript(28,this.frame29);
      }
      
      internal function frame29() : *
      {
         stop();
         parent.visible = false;
      }
   }
}

