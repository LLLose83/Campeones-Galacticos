package players.aliens
{
   public class AlienInfo
   {
      
      public var alienID:String;
      
      public var name:String;
      
      public var xp:int;
      
      public var lvl:int;
      
      public var hp:int;
      
      public var mp:int;
      
      public var current_hp:int;
      
      public var current_mp:int;
      
      public var strength:int;
      
      public var defense:int;
      
      public var agility:int;
      
      public var trainedStr:int;
      
      public var trainedDef:int;
      
      public var trainedAgl:int;
      
      public var maxTrainedStr:int;
      
      public var maxTrainedDef:int;
      
      public var maxTraindedAgl:int;
      
      public var money_value:int;
      
      public var xp_value:int;
      
      public var alienData:Object;
      
      public function AlienInfo()
      {
         super();
         this.xp = 0;
         this.lvl = 0;
         this.hp = 0;
         this.mp = 0;
         this.current_hp = 0;
         this.current_mp = 0;
         this.strength = 0;
         this.defense = 0;
         this.agility = 0;
         this.trainedStr = 0;
         this.trainedDef = 0;
         this.trainedAgl = 0;
         this.money_value = 0;
         this.xp_value = 0;
         this.name = "";
      }
      
      public function get totalStr() : int
      {
         return this.strength + this.trainedStr;
      }
      
      public function get totalDef() : int
      {
         return this.defense + this.trainedDef;
      }
      
      public function get totalAgl() : int
      {
         return this.agility + this.trainedAgl;
      }
      
      public function get maxStr() : int
      {
         return this.strength + this.maxTrainedStr;
      }
      
      public function get maxDef() : int
      {
         return this.defense + this.maxTrainedDef;
      }
      
      public function get maxAgl() : int
      {
         return this.agility + this.maxTraindedAgl;
      }
   }
}

