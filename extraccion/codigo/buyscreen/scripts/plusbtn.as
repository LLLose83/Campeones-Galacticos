package
{
   import buttons.RollOutBtn;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol66")]
   public dynamic class plusbtn extends RollOutBtn
   {
      
      public function plusbtn()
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

