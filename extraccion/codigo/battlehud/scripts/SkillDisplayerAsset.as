package
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol609")]
   public dynamic class SkillDisplayerAsset extends MovieClip
   {
      
      public var defenseP2:MovieClip;
      
      public var attackP2:MovieClip;
      
      public var defenseP1:MovieClip;
      
      public var attackP1:MovieClip;
      
      public function SkillDisplayerAsset()
      {
         super();
         addFrameScript(0,this.frame1);
      }
      
      internal function frame1() : *
      {
         stop();
      }
   }
}

