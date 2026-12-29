package battlehud_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol15")]
   public dynamic class critical_hit_mc_283 extends MovieClip
   {
      
      public var critical_mc:critical_hit_base_mc;
      
      public var hp_mc:MovieClip;
      
      public function critical_hit_mc_283()
      {
         super();
         addFrameScript(13,this.frame14);
      }
      
      internal function frame14() : *
      {
         stop();
      }
   }
}

