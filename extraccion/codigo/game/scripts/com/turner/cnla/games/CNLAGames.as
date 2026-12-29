package com.turner.cnla.games
{
   import flash.external.ExternalInterface;
   import flash.system.Security;
   
   public class CNLAGames
   {
      
      public function CNLAGames()
      {
         super();
         Security.allowDomain("*");
         if(!ExternalInterface.available)
         {
            throw new Error("## CNLA Gamification - ExternalInterface must be enabled");
         }
         trace("## CNLA Gamification version " + this.getVersion());
      }
      
      public function notifyAction(param1:String) : Boolean
      {
         trace("## CNLA Gamification - notifyAction(\'" + param1 + "\')");
         return ExternalInterface.call("_swcNotifyAction",param1) as Boolean;
      }
      
      public function setPoints(param1:int) : Boolean
      {
         trace("## CNLA Gamification - setPoints(" + param1 + ")");
         return ExternalInterface.call("_swcSetPoints",param1) as Boolean;
      }
      
      public function getVersion() : String
      {
         return ExternalInterface.call("_swcGetVersion") as String;
      }
   }
}

