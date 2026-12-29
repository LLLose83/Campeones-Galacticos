package players.aliens
{
   import flash.display.MovieClip;
   
   public class AlienViewScreen extends MovieClip
   {
      
      public var omnitrixIndex:String;
      
      public function AlienViewScreen(param1:String = "Watch2")
      {
         this.omnitrixIndex = param1;
         super();
      }
      
      public function setOmnitrixIndex(param1:String) : void
      {
         this.omnitrixIndex = param1;
      }
   }
}

